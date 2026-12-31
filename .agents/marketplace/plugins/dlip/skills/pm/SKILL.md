---
name: pm
description: "Use $dlip:pm run to manage ready issues across separate Leads and isolated teams. Use $dlip:pm status for a read-only summary."
---

# Project manager

With no subcommand show `$dlip:pm run` and `$dlip:pm status`. Read [project policy](../../references/project.md)
and select [Backlog.md](../../references/issues/backlog.md) or
[no tracker](../../references/issues/none.md). `status` reports owners,
ready work, blockers, evidence and cleanup from known local information.
Label stale information. Never fetch, poll, launch, claim or clean up for status.

## Run

1. Use one PM in the primary checkout. Reconcile outstanding receipts,
   issues, worktrees, handoffs and partial deliveries. Reserve active, blocked,
   uncertain and awaiting-ship teams. Never take over a live Lead.
2. Check [execution requirements](../../references/execution/check.md).
   Stop before claiming if a separate delegating Lead or isolation is
   unavailable. The PM cannot act as Lead. Check the agreed target, baseline,
   project policy, board and approved revisions on the fetched target.
3. Resolve all PM blockers before claiming. Confirm the Lead has the same
   workflow, approved project inputs and a usable return channel. If an
   input changes, pause that assignment and reconcile before proceeding.
   Use the backend's ready list and ordering. Observe `execution.max_teams`
   and lower provider limits. Reserve exclusive writers and scarce resources
   across teams. Recheck eligibility immediately before each claim.
4. Claim one issue per Lead using the backend procedure. Pass
   `$dlip:team implement <id>`, the [team file](../team/SKILL.md) for
   harnesses without namespacing, the approved inputs and claim, limits,
   target, review requirements and [delivery rules](../../references/delivery.md).
   Verify the receipt and actual initial child HEAD before edits. Keep the
   claim on uncertain launch. Release only a confirmed non-start.
5. On wake or explicit request reconcile the owner and latest target. The PM
   alone writes live progress in the primary board until handing exclusive
   ownership to the Lead for closure. Route questions to the user, changed
   scope to [design](../design/SKILL.md), and replies through the original
   assignment. Relay only explicit user delivery instructions. Never issue
   ship on the user's behalf. Check the result even after a worker exits.
6. Recompute readiness after verified closure. Resume pending synchronization
   or cleanup without a new assignment. Use `$dlip:pm run` to resume when
   idle. There is no background watcher.

## Cleanup after delivery

Only the PM may clean up, and only for `after-verified-delivery`. Verify
the issue, evidence, changes, integration and Done record on the fetched
target. For ancestry-preserving merges confirm delivered → integration →
target with `git merge-base --is-ancestor` for both links. An open PR,
branch push or successful worker alone is insufficient.

Hold the [integration lock](../../references/shipping/ship.md) through final
checks and cleanup. Match host, owner, branch, tip and dedicated workspace.
Check retention requests, archive hooks, running agents, reviews, users,
dirty or untracked files, valuable ignored files, submodules and unmerged
commits. Preserve evidence and inputs outside the child and verify they
open. Keep primary, adopted, shared or ambiguous workspaces. Use the recorded
execution procedure for release and removal. Never force cleanup.

For the recorded merged implementation topic only, verify exact local
and remote tips independently against the receipt and fetched target.
Skip absent, checked-out, moved, protected or shared refs. Delete the
local branch safely and use an expected-tip lease for remote deletion.
Verify both results. Keep board history and retry only incomplete steps.
