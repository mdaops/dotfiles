# Dotfiles

One repository for macOS (AeroSpace, sketchybar) and Linux (Hyprland), with
shared Ghostty, tmux, Neovim, zsh and Codex settings.

## Install

Needs GNU stow (`brew install stow` or `pacman -S stow`). From the repository root:

```sh
scripts/install -n   # dry run: show what would be linked
scripts/install      # link for this platform, then render the theme
```

The script links everything except the other platform's folders (macOS skips
`hypr` and `nushell`; Linux skips `sketchybar` and `aerospace`). It also points
Ghostty at `platform/macos.conf` or `platform/linux.conf`, links the Codex theme
into `~/.codex/themes`, and builds sketchybar's CPU helper.

App state never lives here. gcloud, gh, herdr, beacon and similar folders stay
in `~/.config` as real directories, and `.gitignore` blocks them. The repository
is public: put machine-specific settings and credentials in `~/.zshrc.local`,
which `.zshrc` sources last and git never sees.

## Secret guard

This repository is public, so three layers stop credentials getting in:

1. **Pre-commit hook** (`scripts/hooks/pre-commit`, enabled by `scripts/install`).
   It refuses app-state folders and credential files, any binary that is not an
   image (core dumps and builds hide secrets scanners cannot read), text files
   over 1 MB, and anything gitleaks flags. Needs `gitleaks` installed.
2. **CI** (`.github/workflows/secrets.yml`) runs gitleaks on every push and pull
   request, catching commits from machines without the hook.
3. **GitHub push protection** rejects pushes containing known token formats.

Keep secrets in `~/.zshrc.local` and app state in `~/.config`. If a secret does
land in a commit, rotate it first: rewriting history does not un-leak it.

## Theme

Every app reads colours from one palette. Palettes live in `themes/*.toml`; the
current one is Cathode Amber, which matches Rex's dark theme.

```sh
scripts/theme --list                 # available palettes; * marks the current one
scripts/theme cathode-amber --reload # switch, then reload tmux, sketchybar, Hyprland
```

`scripts/theme` writes these files, which are committed so a fresh checkout works
without running it. Edit the TOML, never the generated files.

| App | Generated file | Used by |
|---|---|---|
| Ghostty | `.config/ghostty/themes/current` | `theme = current` |
| tmux | `.config/tmux/theme.conf` | `source-file` in `tmux.conf` |
| sketchybar | `.config/sketchybar/theme.sh` | sourced by `colors.sh` |
| Hyprland, hyprlock | `.config/hypr/theme.conf` | `source =` and `$accent`-style variables |
| Neovim | `.config/nvim/lua/theme.lua` | Gruvbox palette overrides |
| Codex | `.config/codex/themes/current.tmTheme` | `theme = "current"` in `~/.codex/config.toml` |

Starship uses named ANSI colours, so it follows the terminal palette with no file
of its own. Restart Neovim and reload Ghostty's config after switching.

To add a palette, copy `themes/cathode-amber.toml` and change the values. The
`[ui]` roles (surface, border, muted, accent, ...) drive bars, borders and the
editor; the `[ansi]` lists are the terminal's 16 colours. `comment` and the
`[diagnostics]` table are optional and fall back to the shared roles.

## Agent planning

Shared Pi and Claude Code planning skills live in `.agents/skills/`.
See [setup and usage](agents/README.md). Durable work state lives separately
in `mdaops/plans`, located through `PLANS_DIR` or an explicit task path.

## Neovim on macOS

Use **Neovim 0.12 or newer**: this configuration uses the current
`nvim-treesitter` API and native LSP configuration. Install the Command Line
Tools for native plugin/parser builds, plus the common runtime dependencies:

```sh
xcode-select --install
brew install neovim ripgrep fd tree-sitter node python go
```

Check `nvim --version` before starting. Link this repository's `.config/nvim`
to `~/.config/nvim`, backing up any existing configuration first. Lazy installs
plugins on first launch; Mason installs configured language servers and formatters.
Run `:checkhealth base` and `:checkhealth mason` afterwards.

- Homebrew's bin directory must be on `PATH` (`/opt/homebrew/bin` on Apple Silicon,
  `/usr/local/bin` on Intel). The same applies to Nix and language toolchains.
- Zig/ZLS and WIT servers are optional, separately installed tools. Zig and ZLS
  are resolved from `PATH`, with `~/.local/bin` fallbacks. WIT also checks
  `~/.cargo/bin` and is enabled only when installed.
- Elixir and KCL integrations have been removed.
- Terraform documentation links use macOS `open` rather than Linux `xdg-open`.
- Clipboard access uses Neovim's automatic provider selection (`pbcopy`/`pbpaste`
  on macOS); no Linux clipboard utility is required.
- `~/brain` is the optional Obsidian vault. Workspace shortcuts reference personal
  directories; adjust them to suit the machine. Tmux shortcuts require tmux.
- Install the language toolchains you use (for example Rust via rustup, Terraform,
  or a JDK for Metals) and a Nerd Font for icons.

Hyprland configuration is Linux-only; `scripts/install` does not link it on
macOS. Shell plugins below use Nix on either platform, independently of
Homebrew's Neovim installation.

## Zsh tooling

Install the shell integrations into your user Nix profile:

```sh
nix profile add nixpkgs#fzf nixpkgs#fd nixpkgs#zoxide \
  nixpkgs#zsh-autosuggestions nixpkgs#zsh-syntax-highlighting \
  nixpkgs#zsh-completions nixpkgs#zsh-history-substring-search \
  nixpkgs#bat nixpkgs#delta
```

With `~/.zshrc` linked to this repository's `.zshrc`, open a new shell or run
`exec zsh` to load them. Oh My Zsh is optional.

- **Ctrl-R**: fuzzy search command history.
- **Ctrl-T**: fuzzy select files with syntax-highlighted bat previews, including
  hidden files but excluding `.git`. **Ctrl-/** toggles the preview.
- **Alt-C**: fuzzy select a directory.
- **Right arrow** at the end of the line: accept a history autosuggestion.
- **Tab**: case-insensitive completion with an arrow-key menu and extra definitions.
  **Shift-Tab** moves backwards through the menu.
- **↑/↓**: search history for the text you've typed, skipping duplicate matches.
- **`z <name>`**: jump to a frequently visited directory; **`zi`** selects interactively.
- Syntax highlighting marks commands as you type.

The integrations are loaded only when installed. Syntax highlighting loads last
so that it can wrap the other integrations' editing widgets.

## Git diffs

After installing delta, include the shared configuration once (adjust the path if
this repository lives elsewhere):

```sh
git config --global --add include.path "$HOME/gh/dotfiles/.config/git/delta.gitconfig"
```

Git diffs use delta with syntax highlighting and line numbers. In its pager,
**n/N** jump between files. Interactive staging retains Git's normal controls.
Use `git --no-pager diff` for unpaged output. Your Git identity is left unchanged.
