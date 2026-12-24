-- Fills gaps in `blood lsp`, which has no references or completion and fails
-- silently. Uses the compiler's CLI, so results reflect files as saved.
local M = {}

local function notify(message, level)
  vim.notify(message, level or vim.log.levels.INFO, { title = 'Blood' })
end

local function client_for(bufnr)
  return vim.lsp.get_clients({ bufnr = bufnr, name = 'blood' })[1]
end

---Run `blood ... --json` in `root`; `done` gets the decoded output, or nil and an error.
local function run(root, args, done)
  local cmd = vim.list_extend({ M.cmd or 'blood' }, args)
  table.insert(cmd, '--json')
  local ok, err = pcall(vim.system, cmd, { cwd = root, text = true, timeout = 60000 }, function(out)
    vim.schedule(function()
      local decoded, data = pcall(vim.json.decode, out.stdout or '')
      if decoded and type(data) == 'table' and data.ok ~= false then
        return done(data)
      end
      local message = decoded and type(data) == 'table' and data.message or vim.trim(out.stderr or '')
      done(nil, message ~= '' and message or ('blood exited with code ' .. out.code))
    end)
  end)
  if not ok then
    done(nil, tostring(err))
  end
end

-- References ----------------------------------------------------------------

---Lines of `path`, preferring an open buffer.
local function lines_of(path)
  local bufnr = vim.fn.bufnr(path)
  if bufnr ~= -1 and vim.api.nvim_buf_is_loaded(bufnr) then
    return vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
  end
  return vim.fn.filereadable(path) == 1 and vim.fn.readfile(path) or nil
end

---Find the qualified name under the cursor, such as `kube.runtime.Workers.open`.
local function resolve(client, bufnr, done)
  local params = vim.lsp.util.make_position_params(0, client.offset_encoding)

  local function from_hover()
    client:request('textDocument/hover', params, function(_, hover)
      local text = hover and hover.contents and hover.contents.value or ''
      local head = text:match '```blood\n(.-)\n```' or ''
      for _, keyword in ipairs { 'fn', 'struct', 'enum', 'trait', 'service', 'layer', 'const', 'type', 'bundle' } do
        local name = head:match('%f[%w]' .. keyword .. '%s+([%w_%.]+)')
        if name then
          -- Hover leaves the namespace out. On a declaration, the position gives it.
          return client:request('workspace/symbol', { query = name }, function(_, symbols)
            for _, symbol in ipairs(symbols or {}) do
              local range = symbol.location.range
              if symbol.location.uri == params.textDocument.uri and range.start.line == params.position.line then
                return done(symbol.name)
              end
            end
            done(name)
          end, bufnr)
        end
      end
      done(nil)
    end, bufnr)
  end

  client:request('textDocument/definition', params, function(_, location)
    location = location and (location[1] or location)
    if not location or not location.uri then
      return from_hover()
    end
    local start, finish = location.range.start, location.range['end']
    local line = (lines_of(vim.uri_to_fname(location.uri)) or {})[start.line + 1] or ''
    local name = line:sub(start.character + 1, finish.character)
    client:request('workspace/symbol', { query = name }, function(_, symbols)
      for _, symbol in ipairs(symbols or {}) do
        if symbol.location.uri == location.uri and symbol.location.range.start.line == start.line then
          return done(symbol.name)
        end
      end
      from_hover()
    end, bufnr)
  end, bufnr)
end

---The compiler reports which definitions use a name, not where in them, so
---find the lines by looking for the name inside each one.
local function uses(root, caller, name)
  local path = vim.fs.joinpath(root, caller.file)
  local lines = lines_of(path)
  if not lines then
    return {} -- std lives inside the compiler
  end
  local pattern = '%f[%w_]' .. vim.pesc(name:match '[%w_]+$') .. '%f[^%w_]'
  local items, declared = {}, false
  for lnum = caller.line, #lines do
    local line = lines[lnum]
    if declared and line:match '^%l' then
      break -- the next definition
    end
    declared = declared or line:match '^%l' ~= nil
    local code = line:gsub('//.*', '')
    local col = code:find(pattern)
    if col then
      table.insert(items, { filename = path, lnum = lnum, col = col, text = vim.trim(line) })
    end
    if line:match '^}' then
      break
    end
  end
  if #items == 0 then
    items[1] = { filename = path, lnum = caller.line, col = 1, text = caller.name }
  end
  return items
end

---List every use of the symbol under the cursor across the workspace.
function M.references()
  local bufnr = vim.api.nvim_get_current_buf()
  local client = client_for(bufnr)
  if not client then
    return notify('blood lsp is not attached', vim.log.levels.WARN)
  end
  local root = client.root_dir or vim.fn.getcwd()
  resolve(client, bufnr, function(name)
    if not name then
      return notify 'No workspace symbol under the cursor (local variables are not supported)'
    end
    run(root, { 'show', '--callers', '--all', name }, function(data, err)
      if not data then
        return notify(err, vim.log.levels.WARN)
      end
      local items, seen = {}, {}
      for _, caller in ipairs(data.callers or {}) do
        for _, item in ipairs((caller.depth or 1) == 1 and uses(root, caller, name) or {}) do
          local key = item.filename .. ':' .. item.lnum
          if not seen[key] then
            seen[key] = true
            table.insert(items, item)
          end
        end
      end
      if #items == 0 then
        return notify('No references to ' .. name)
      end
      vim.fn.setqflist({}, ' ', { title = 'References: ' .. name, items = items })
      if #items == 1 then
        return vim.cmd.cfirst()
      end
      require('telescope.builtin').quickfix { prompt_title = 'References: ' .. name }
    end)
  end)
end

-- Completion ----------------------------------------------------------------

local indexes = {} -- root -> { tree, std, loading, stale }

---Add symbols to a tree of dotted names: tree.children.kube.children.runtime...
---The first to describe a name wins.
local function insert(tree, symbols)
  for _, symbol in ipairs(symbols) do
    local name = symbol.name
    if symbol.kind ~= 'impl' and symbol.kind ~= 'test' and name:match '^[%w_%.]+$' and not name:find '_for_' then
      local node = tree
      for part in name:gmatch '[^%.]+' do
        node.children = node.children or {}
        node.children[part] = node.children[part] or {}
        node = node.children[part]
      end
      if not node.kind then
        node.kind, node.sig, node.public = symbol.kind, symbol.sig, symbol.visibility == 'pub'
      end
    end
  end
end

---Symbols that the compiler only lists in a definition's source: the operations
---of a service or trait, and the variants of an enum.
local function members(definition)
  local found = {}
  local function add(name, kind, sig)
    table.insert(found, { name = definition.name .. '.' .. name, kind = kind, sig = sig, visibility = 'pub' })
  end
  local text = definition.text:gsub('//[^\n]*', '')
  local body = text:match '%f[%w]enum%s[^{]*{(.*)}'
  if body then
    body = body:gsub('%b{}', ''):gsub('%b()', '')
    for variant in body:gmatch '%f[%w_]%u[%w_]*' do
      add(variant, 'variant')
    end
  else
    for name, rest in text:gmatch '\n%s+fn%s+([%w_]+)([^\n]*)' do
      add(name, 'fn', 'fn ' .. definition.name .. '.' .. name .. rest:gsub('[;{]%s*$', ''))
    end
  end
  return found
end

---Load the workspace's symbols in the background, keeping the old ones meanwhile.
local function refresh(root)
  local index = indexes[root] or {}
  indexes[root] = index
  if index.loading then
    index.stale = true
    return
  end
  index.loading, index.stale = true, false

  local public, std, all
  local waiting = 0
  local function settle()
    index.loading = false
    if index.stale then
      refresh(root)
    end
  end
  local function finish()
    waiting = waiting - 1
    if waiting > 0 then
      return
    end
    index.std = std or index.std
    if not public or #public == 0 then
      return settle()
    end
    local tree, owners = {}, {}
    for _, symbols in ipairs { public, index.std or {} } do
      insert(tree, symbols)
      for _, symbol in ipairs(symbols) do
        if symbol.kind == 'service' or symbol.kind == 'trait' or symbol.kind == 'enum' then
          table.insert(owners, symbol.name)
        end
      end
    end
    -- The names-only list adds private definitions, usable in their own namespace.
    insert(
      tree,
      vim.tbl_filter(function(symbol)
        return not vim.startswith(symbol.name, 'std.')
      end, all or {})
    )
    index.tree = tree
    run(root, vim.list_extend({ 'show' }, owners), function(data)
      for _, definition in ipairs(data and data.items or {}) do
        insert(tree, members(definition))
      end
      settle()
    end)
  end
  local function fetch(args, store)
    waiting = waiting + 1
    run(root, args, function(data)
      store(data)
      finish()
    end)
  end

  fetch({ 'map', '--sig', '--all' }, function(data)
    public = data and data.sigs
  end)
  fetch({ 'map', '--names', '--all' }, function(data)
    all = data
  end)
  if not index.std then
    fetch({ 'map', 'std', '--sig', '--all' }, function(data)
      std = data and data.sigs
    end)
  end
end

local function walk(node, path)
  for part in path:gmatch '[^%.]+' do
    node = node and node.children and node.children[part]
  end
  return node
end

local keywords = vim.split(
  'break catch const continue defer else enum errdefer fail fails fn for if impl in is let loop match move mut namespace needs priv provide pub return service struct test trait try type view while',
  ' '
)
local prelude = { 'Box', 'Eq', 'Map', 'Option', 'Result', 'Vec' }

local source = {}

function source.get_debug_name()
  return 'blood'
end

function source.get_trigger_characters()
  return { '.' }
end

function source.get_keyword_pattern()
  return [[\h\w*]]
end

function source.is_available()
  return vim.bo.filetype == 'blood'
end

function source.complete(_, params, callback)
  local bufnr = params.context.bufnr
  local client = client_for(bufnr)
  local index = client and client.root_dir and indexes[client.root_dir]
  local before = params.context.cursor_before_line
  if before:match '^%s*//' then
    return callback { items = {} }
  end

  local kinds = vim.lsp.protocol.CompletionItemKind
  local kind_of = {
    fn = kinds.Function,
    const = kinds.Constant,
    struct = kinds.Struct,
    enum = kinds.Enum,
    trait = kinds.Interface,
    service = kinds.Interface,
    layer = kinds.Class,
    bundle = kinds.Class,
    refined = kinds.Struct,
    variant = kinds.EnumMember,
  }
  local items, seen = {}, {}
  local function add(label, kind, sig)
    if not seen[label] then
      seen[label] = true
      table.insert(items, {
        label = label,
        kind = kind,
        documentation = sig and { kind = 'markdown', value = '```blood\n' .. sig .. '\n```' } or nil,
      })
    end
  end

  -- Private names are only offered inside their own namespace.
  local function add_children(node, own)
    for name, child in pairs(node and node.children or {}) do
      if child.public or own or (not child.kind and child.children) then
        add(name, kind_of[child.kind] or kinds.Module, child.sig)
      end
    end
  end

  local namespace
  for lnum = params.context.cursor.row, 1, -1 do
    local line = vim.api.nvim_buf_get_lines(bufnr, lnum - 1, lnum, false)[1] or ''
    namespace = line:match '^namespace%s+([%w_%.]+)'
    if namespace then
      break
    end
  end

  local tree = index and index.tree
  local path = before:match '([%a_][%w_%.]*)%.[%w_]*$'
  if path then
    if tree then
      if namespace then
        add_children(walk(tree, namespace .. '.' .. path), true)
      end
      add_children(walk(tree, path), path == namespace)
      if vim.tbl_contains(prelude, path) then
        add_children(walk(tree, 'std.' .. path), false)
      end
    end
  elseif not before:match '%.[%w_]*$' then
    for _, keyword in ipairs(keywords) do
      add(keyword, kinds.Keyword)
    end
    for _, name in ipairs(prelude) do
      add(name, kinds.Struct, tree and (walk(tree, 'std.' .. name) or {}).sig)
    end
    if tree then
      for name in pairs(tree.children or {}) do
        add(name, kinds.Module)
      end
      if namespace then
        add_children(walk(tree, namespace), true)
      end
    end
  end
  callback { items = items, isIncomplete = not tree }
end

M.source = source

-- Health --------------------------------------------------------------------

local warned = {} -- root -> last message shown

---When a project doesn't resolve, the server stays attached and answers with
---nothing (anomalyco/blood#2127). Notice that, and ask the CLI why.
local function check_health(client, bufnr)
  if not vim.api.nvim_buf_is_valid(bufnr) or client:is_stopped() then
    return
  end
  local has_code = vim.iter(vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)):any(function(line)
    return line:match '^fn%s' or line:match '^pub%s' or line:match '^priv%s' or line:match '^struct%s'
  end)
  if not has_code then
    return
  end
  local root = client.root_dir
  client:request('textDocument/documentSymbol', { textDocument = vim.lsp.util.make_text_document_params(bufnr) }, function(_, symbols)
    if symbols and #symbols > 0 then
      warned[root] = nil
      return
    end
    if #vim.diagnostic.get(bufnr) > 0 then
      return -- the server is working and has already said what is wrong
    end
    run(root, { 'check' }, function(data, err)
      local message = data and 'blood lsp returned no symbols for this file' or err
      if warned[root] ~= message then
        warned[root] = message
        notify('blood lsp is not working here:\n' .. message, vim.log.levels.WARN)
      end
    end)
  end, bufnr)
end

---@param cmd string path to the blood executable
function M.setup(cmd)
  M.cmd = cmd
  local group = vim.api.nvim_create_augroup('blood', { clear = true })
  vim.api.nvim_create_autocmd('LspAttach', {
    group = group,
    callback = function(args)
      local client = vim.lsp.get_client_by_id(args.data.client_id)
      if not client or client.name ~= 'blood' or not client.root_dir then
        return
      end
      vim.keymap.set('n', 'gr', M.references, { buffer = args.buf, desc = 'LSP: [G]oto [R]eferences' })
      if not indexes[client.root_dir] then
        refresh(client.root_dir)
      end
      check_health(client, args.buf)
    end,
  })
  vim.api.nvim_create_autocmd('BufWritePost', {
    group = group,
    pattern = '*.blood',
    callback = function(args)
      local client = client_for(args.buf)
      if client and client.root_dir then
        refresh(client.root_dir)
        check_health(client, args.buf)
      end
    end,
  })
end

return M
