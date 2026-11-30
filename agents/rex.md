# Rex and durable planning

Plans and handoffs in a shared checkout hold durable work state. Rex hosts live coordinator and
worker sessions and reports each agent's status. Workers save updates first, then notify the
coordinator with plan/assignment IDs and the handoff path.

The runtime procedure is in .agents/skills/coordinator-start/rex.md, with the rex-worker helper
beside it. Herdsman supplies the stop observer and routes every wake through Rex. General Rex
CLI use comes from the rex skill that Rex installs (`rex skill setup`); the installed binary's
help remains authoritative for syntax.

Each coordinator uses one Rex session with a window per worker. Runtime IDs remain local;
branches, PRs and handoffs are synced using plan-sync. Controlling a session other than your own
requires explicit user authorization for that named session.

Herdsman delivers wakes through Rex, so Rex must be running to send one. The stop observer runs
only while its coordinator's session exists. Save handoffs even if notifications fail.

Optional Pi fallback: pi-scheduler 0.3.2 was tested with Pi 1.3.0, loaded only into the
coordinator via `pi -e <reviewed-extension-path>`. It is not bundled or globally installed here.
Its cwd-scoped `.pi/scheduler.json` must not be shared by concurrently scheduled coordinators.
Use five-minute checks, preserve unrelated schedules, and delete only the owned schedule on
completion/transfer. The timer runs only while Pi is open; no service or ten-second guarantee is
implied.
