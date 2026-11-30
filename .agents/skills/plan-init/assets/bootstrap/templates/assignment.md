# Assignment

Plan ID:
Assignment ID:
Runner / requested model:
Verified model identifier / availability evidence:
Runtime selected-model evidence:
Logical owner:
Plans repository / integration branch:
Handoff delivery branch or PR:
Code repository / branch / PR:
Publication authority and route:
Local binding record: local/ (checkout paths, machine/session/window/block IDs, observer registry)
Coordinator scope and ownership revision:
Notification authority:
Handoff path: handoffs/<plan-id>--<assignment-id>.md

## Read first
The plan, linked context, repository instructions, working-agreement.md, coordinators/updates.md, coordinators/sync.md and latest assignment handoff. Read the coordinator-start skill's rex.md before runtime control.

## Outcome and boundaries
Bounded outcome, scope, dependencies and overlapping work to avoid.

## Completion checks
Relevant plan criteria, evidence and checks needing another environment.

## Reporting
Write your handoff after meaningful progress, decisions, blockers and before stopping. Distinguish implemented from verified. Publish authorized code commits/PRs, then handoff evidence using the agreed route. In a shared checkout the coordinator serializes Git publication. Record unsynced outputs explicitly.

Notify the verified coordinator at every stop: completed, blocked on a permission or decision, or waiting on CI, review or another agent. Save the handoff first. Waiting is reported, never a reason to defer the notification; a later result is a new notification. Include plan/assignment ID, handoff path and published ref. Do not assume an old machine binding is current. Save failed-delivery evidence; plan-sync/fallback can discover the durable update. The coordinator owns shared lifecycle state. This assignment does not expand publication, merge or deployment authority.
