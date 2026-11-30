# Rex runtime for coordinators and workers

Rex is the terminal runtime. Plans and handoffs hold work state; Rex only hosts live sessions.
Read the installed rex skill for general CLI use. This page covers what coordination adds.
Runtime state never proves completion.

## Access

You are inside Rex when `REX_BLOCK` is set and `rex whoami --json` resolves it. Controlling any
session but your own needs explicit user authorization for that named session; record it and
target it by full ID. Never set `REX_BLOCK` or `REX_SERVER` yourself. Without access, work on
files and report runtime pending.

## Commands

[rex-worker](rex-worker), beside this page, does each runtime step in one command and prints
JSON. Run it from the plans checkout, or set `PLANS_DIR`; it finds Herdsman through the configured
`herdsman` MCP server unless `HERDSMAN_DIR` is set. Its registry,
`$PLANS_DIR/local/rex/<coord-id>.json`, is ignored local state.

| Step | Command |
| --- | --- |
| Start or resume | `rex-worker session <repository-id> <coord-id> [session-label]` |
| Launch a worker | `rex-worker launch <coord> <worker> <checkout> <source> --model <id> --handoff <path>` |
| Confirm its channel | `rex-worker consent <coord-id> <worker-id>` |
| Bind a worker | `rex-worker bind <coord-id> <worker-id>` |
| Worker states | `rex-worker status <coord-id>` |
| Close a worker | `rex-worker close <coord-id> <worker-id>` |

- `session` finds or creates the session labelled with the coordinator ID (pass a label with a
  plans-repository prefix when IDs collide), starts or restarts the stop observer, and prunes
  registered workers whose blocks are gone. Run it at every startup or resume.
- `launch` opens a window named for the worker, without focus, registers it with the
  observer and starts Claude Code with `Read <plans>/<source> and follow it.` as its first
  prompt, so nothing is typed into the terminal. `<source>` is the plan naming the handoff;
  pass that handoff as `--handoff` so the observer knows when the worker has reported.
  Workers receive by default: launch adds the Herdsman channel flag, which shows a startup
  warning. The result's `consent` is `pending` for that warning, `trust-pending` for folder
  trust (always the user's), or `not-needed`. `--sender-only` skips the channel.
  `--resume <conversation>` resumes an existing Claude Code conversation (one carried over from
  another terminal, say) instead of sending a first prompt. `-- <argv>` runs another program
  instead, sender-only.
- `consent` confirms the channel warning once, after checking the worker's command, the
  Herdsman MCP server and the exact screen, records evidence under `local/herdsman/`, then
  binds the worker. Run it only when the user's Claude Code permissions allow
  `rex-worker consent`; that rule is their standing decision. Call it from the plans checkout
  as `~/.claude/skills/coordinator-start/rex-worker consent <coord> <worker>`, with nothing in
  front, so the rule matches. Otherwise ask the user to confirm in the worker's tab, then
  run `bind`. `consent <coord-id> --coordinator` does the same for the coordinator's own
  `Coordinator` tab, for whoever starts it; the coordinator then binds itself.
- `close` refuses a window that holds anyone else's block. Follow the lifecycle rules in
  coordinators/updates.md before closing.

A label is navigation, not ownership. To bring this coordinator's own tab into its session,
transfer its window; blocks keep their IDs and programs. Move nothing that is not yours:

```sh
rex api call -s "$REX_BLOCK" session.transfer_window '{"window_id":"<W>","to_session_id":"<S>"}'
```

## Status

Agents report their own state with the program status protocol (OSC 7501).

| State | Meaning |
| --- | --- |
| `working` | Running a turn. |
| `idle`, `done` | Waiting for input; `done` means unseen results. Not task completion. |
| `blocked` | Waiting on a person. `kind` is `permission`, `question` or `auth`; `msg` says why. |
| `error` | Failed and stopped. |
| `consent-pending`, `trust-pending` | Stopped at a startup prompt, which reports no status. |
| `none` | The program does not report status. Rex cannot see its state; tell the user. |
| `gone` | The block no longer exists. |

Claude Code reports `working`, `done` and `blocked` (checked with 2.1.332). Check any other
runner once after launch. For a `blocked` worker, read the screen and ask the user; never answer
trust, login, tool or MCP prompts. The one exception is the development-channel warning, through
`rex-worker consent` as above.

## Stop observer

Herdsman's `rex/observer.lua` runs in the session's `observer` window. It sends one wake per
worker stop through Rex: newly `blocked`, `working` to `idle`/`done` without a new handoff,
`error`, or exit, with
sender `rex-observer:<worker-id>`. A worker whose `--handoff` was written during that stretch of
work has reported itself, so its idle/done stop is only logged ("reported itself, no wake"): expect
one wake per report. Wakes are logged there and not retried. It stops with the
session or a Rex restart; `rex-worker session` restarts it.

## Reading and messaging workers

- Read: `rex capture -s "$S" -b "$B" --trim --unwrap | tail -n 120`.
- Message a dedicated worker only to forward a published decision or continuation, never as a
  notification. First confirm `idle` or `done` and an empty prompt on screen, so no draft is
  overwritten. Then `rex send -s "$S" -b "$B" "<text>" && rex send-key -s "$S" -b "$B" enter`,
  and confirm the state turns `working`. Multi-line text arrives as one message.
- Never type into a human-facing session or your own pane.

## Other machines

Use `-S <host-label>` before the command, after `rex hosts check --json` shows that host up. Rex
falls back to the local server without an error when the host does not answer, so verify with
`rex -S <host-label> whoami --json` before acting. IDs and sessions are per host. rex-worker
uses the local server only.
