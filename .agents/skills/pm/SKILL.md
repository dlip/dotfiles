---
name: pm
description: "Use $pm for product vision, roadmap, feature specifications, baselines, milestone retrospectives, status, temporary approval boosts, reset, pausing new assignments and running approved work."
---

# Project manager

Read [project policy](../project/references/project.md). Use the current Git root.
Select [Backlog.md](../project/references/issues/backlog.md) or
[no tracker](../project/references/issues/none.md) from `issues.backend`.
Load only the procedure needed for the request. Match direct natural-language
pause, run, boost or reset requests before treating an unknown or missing subcommand
as help. For help, show the commands and stop.

| Command | Action |
| --- | --- |
| `$pm vision` | [Review the vision](../project/references/vision.md#review) against plans and evidence. Read-only. |
| `$pm vision update` | [Record agreed changes](../project/references/vision.md#update) to product direction. |
| `$pm roadmap` | [Review priorities](../project/references/roadmap.md#review) against existing work. Read-only. |
| `$pm roadmap update` | [Reconcile the file](../project/references/roadmap.md#update) with verified changes and approved decisions. |
| `$pm spec <feature>` | [Write the feature specification](../project/references/spec.md#feature-specification), automatically request [`$team breakdown`](../team/SKILL.md#breakdown) and present both for approval. |
| `$pm baseline` | [Document existing behaviour](../project/references/spec.md#baseline) separately from feature approval. |
| `$pm retro [milestone]` | [Review delivery across teams](../project/references/retro.md) and [deliver the report](../project/references/retro.md#deliver-a-pm-report) under project policy. |
| `$pm status` | [Report progress](#status) against roadmap outcomes. Read-only. |
| `$pm boost 4h`, `$pm boost 3 4h` or `$pm boost 4 8h` | [Temporarily delegate issue decisions](../project/references/approvals.md#pm-controls). L3 uses judgement; L4 (YOLO) automatically accepts verified positive recommendations. |
| `$pm reset` | [Revoke the boost](../project/references/approvals.md#pm-controls) and return to L2. |
| `$pm pause` | [Stop new assignments](#dispatch-controls) while current work continues. |
| `$pm run` | [Enable dispatch](#dispatch-controls) and [supervise approved issues](#run) with a separate Lead per team. |

Route equivalent direct requests such as “YOLO until 8am” through the same
controls. Only the user may grant, replace or revoke a boost. A
boost does not start implementation. On reset, revoke before troubleshooting
policy drift.

Apply the [development stage](../project/references/development.md) to
specifications, assignments and review. In prototype ask what the user
can try next. Prefer one small experiment over general tooling or polish
within agreed priorities. Don't reopen work for advisory findings.
The PM owns the product specification and prioritization. A separate Lead
owns the technical breakdown. The task owner plans implementation after
assignment. If the feature is missing or ambiguous, clarify it before drafting.

Retro works without a tracker and can review a partial milestone.
Only `run` starts implementation. Planning works without an issue tracker,
a vision, a roadmap or implementation worktrees. Keep delivery and cleanup separate
from planning. Work through open questions with the user and wait for
explicit answers before continuing anything that depends on them, except
for [delegated issue decisions](../project/references/approvals.md).

## Status

Use the [roadmap review](../project/references/roadmap.md#review) to group
verified results, current work, blockers and pending decisions by outcome.
Include the development stage, owners, blocking findings, dependencies, evidence and pending
cleanup. Report whether new dispatch is paused, separately from readiness
and any specific holds. For eligible PM assignments, report local [authority](../project/references/approvals.md#pm-controls),
expiry, outstanding decisions by level and recent delegated approvals with
evidence, including after the user returns.
Derive Ready and Blocked from approval, ownership, dependencies,
unresolved decisions and available evidence. Explain each blocker.
Flag stale or unverified information and work with no clear mapping.
Without a roadmap report the available project and issue state directly.
On any read-only command, never fetch, poll, launch, claim, edit or clean up.

## Dispatch controls

With Backlog, use the installed `python3 -B <project-skill>/scripts/approvals.py`
from the primary checkout. Only change dispatch on the user's direct request.

- `$pm pause` or “don't start any more tasks” → `pause`. Report the pause
  and which assignments continue. Do not claim, launch or backfill another
  issue. Continue all existing assignments, including specialist work,
  reviews, fixes, decisions, delivery and cleanup. Preserve other holds.
  This does not stop planning or user-approved creation of Backlog tasks.
- `$pm run` → `run` once on explicit user invocation, then normal preflight
  and scheduling. Clear only this dispatch pause, not a scoped hold or
  stop instruction. Do not start a second PM or duplicate a claim.
- The pause is shared in the Git common directory and survives restarts.
  Read `dispatch_paused` from the project reader on status and every wake.
  Never invoke the helper's `run` on a wake, retry, boost, reset, restart
  or internal scheduling pass. No timer or automatic restart.
- Require a successful read-only `dispatch` check immediately before each
  new claim **and** launch. On pause or error, skip new work. If paused
  between claim and launch, release only a confirmed non-start using the
  [claim procedure](../project/references/issues/backlog.md#claim-and-dispatch).
  Preserve uncertain ownership and reconcile any in-flight launch.

## Run

With no tracker, stop before dispatch.

1. Use one PM in the primary checkout. Reconcile outstanding receipts,
   issues, worktrees, handoffs and partial deliveries. Reserve active, blocked,
   in-review, uncertain and awaiting-ship teams. Never take over a live Lead.
   If [paused](#dispatch-controls), skip steps 2–4, not supervision or delivery.
2. Check [execution requirements](../project/references/execution/check.md).
   Stop before claiming if a separate delegating Lead or isolation is
   unavailable. The PM cannot act as Lead. Check the agreed target, baseline,
   project policy, board and approved revisions on the fetched target.
3. Resolve all PM blockers before claiming. Confirm the Lead has the same
   published rules, approved project inputs and a usable return channel.
   [Classify input changes](../project/references/project.md#reviewed-inputs)
   before invalidating work or stopping a team.
   Apply [roadmap priorities](../project/references/roadmap.md#scheduling) to
   the backend's eligible issues. Observe `execution.max_teams`
   and lower provider limits. Reserve exclusive writers and scarce resources
   across teams. Recheck eligibility immediately before each claim.
4. Claim one issue per Lead using the backend procedure. Pass
   `$team implement <id>`, the [team skill](../team/SKILL.md), the approved inputs and claim, limits,
   target, approved decision keys and levels (including shipment),
   development stage, required checks and reviews, stopping point and [delivery rules](../project/references/delivery.md).
   For Orca, include the PM's Run ID for [board updates](../project/references/execution/orca.md#update-the-pm-during-implementation).
   Verify the receipt and actual initial child HEAD before edits. Keep the
   claim on uncertain launch. Release only a confirmed non-start.
5. On wake or explicit request reconcile the owner and latest target.
   The PM alone writes the primary board through Done, including plans,
   notes, verified criteria, invalidations and delivery receipts. Apply
   the [review and rework transitions](../project/references/issues/backlog.md#reconcile-progress)
   to the current candidate. Check for [coordination problems](#live-coordination)
   before waiting for delivery. [Resolve decisions](../project/references/approvals.md#resolve-a-decision)
   on each wake and after a boost or reset. Record receipts, recheck holds
   and keep independent work moving. Route unresolved questions to the user, changed
   scope to [`$pm spec`](../project/references/spec.md#feature-specification), and replies
   through the original assignment. For [visual fixes](../team/SKILL.md#visual-fixes),
   present the comparison inline in the first reply showing the result.
   For motion, [embed the synchronized loop](../team/SKILL.md#inline-motion-comparisons)
   before asking for a decision. Use MP4 links as supplements, not
   substitutes. Follow the fallback there if the chat cannot show motion.
   Ask the Lead for missing evidence. When escalating, recommend one option and ask one concrete question.
   Resolve shipment in **In Review**. Use **Awaiting Ship** only when
   waiting for authorization. The Lead prepares the reviewed topic and
   any required retro. The PM alone [integrates, publishes and closes](../project/references/shipping/ship.md#assigned-issues).
   Never impersonate the user or infer delivery from a worker exit.
6. After verified closure, [update the roadmap](../project/references/roadmap.md#update)
   if an outcome changed. Recompute readiness without filling paused slots.
   Resume pending synchronization or cleanup without a new assignment.
   There is no background watcher.

## Live coordination

During `$pm run`, use normal wakes and explicit requests to spot
[team dynamics](../project/references/retro.md#team-dynamics) problems.
Flag a concrete delivery or quality risk, avoidable rework or a recurring
delay when it appears. Compaction, a quiet worker or a full review alone
is not evidence. Never poll or require extra status reports.

Tell the user and the assigned Lead briefly what happened, the observed
impact and the smallest corrective action. Route it through the existing
assignment. Leave specialist scheduling to the Lead. Ask before changing
scope, policy or permissions. Preserve independent review and the agreed approval levels.
A coordination concern alone does not invalidate passing checks.

Keep one short note with the existing evidence. On the next relevant
update, record whether the action helped or remains unverified. Avoid
repeated alerts for the same incident. Do not start a retro or create
follow-up issues automatically.

## Cleanup after delivery

Only the PM may clean up, and only for `after-verified-delivery`. Verify
the issue, evidence, changes, integration and Done record on the fetched
target. For ancestry-preserving merges confirm delivered → integration →
target with `git merge-base --is-ancestor` for both links. An open PR,
branch push or successful worker alone is insufficient.

Before releasing the Lead or deleting its scratch space, confirm the
Lead's [team retro](../project/references/retro.md#after-shipping) was shipped
with the feature on the fetched target or is inapplicable. Keep delivery
and Done intact. Never start a duplicate or automatic milestone retro.

Hold the [integration lock](../project/references/shipping/ship.md) through final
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
