---
name: team
description: "Use $team to break down a specification, implement a task, review changes, report status, save a retrospective or ship explicitly authorized work."
---

# Lead a team

Read [project policy](../project/references/project.md) and the current project's
guidance. Apply the [development stage](../project/references/development.md)
to breakdown, implementation and review. A specialist performs only its
brief and returns evidence. A separately dispatched Lead may delegate
within the assigned checkout.

- `$team breakdown <spec>` returns a [technical breakdown](#breakdown) and stops.
- `$team review [target]` returns [review findings](#review) and stops.
- `$team implement <task>` starts [implementation](#implementation).
  For a tracked issue, require the original PM assignment and follow
  [delivery](../project/references/delivery.md) first. Never claim an issue
  directly or treat its ID as a freeform request.
- `$team retro [issue-id]` follows the [retrospective](../project/references/retro.md)
  procedure for a feature or session. Save the report and stop. Skip
  implementation scheduling and shipping.
- `$team status` summarizes known ownership, evidence, checks and blockers only.
- No arguments means check [execution](../project/references/execution/check.md)
  and Lead readiness, then stop. Report routing and missing capabilities.
  Start no workers. A setup prompt cannot authorize work or publication.
- `$team ship` or standalone `ship` in this team chat (case insensitive)
  follows [shipping](../project/references/shipping/ship.md). On a PM assignment
  relay the request to the PM; never publish from the Lead session.
- For a task led through `$team`, retain the task key, original request,
  selected mode and [retro policy](../project/references/retro.md#after-shipping)
  with the handoff. This includes Solo work and PM-assigned implementation.
  Calling only `ship` in an ordinary chat never creates a team assignment.
  Keep the session and scratch evidence through user feedback, delivery
  and any required retro. Do not generate a report at verification time.
- Keep freeform requests such as `$team Fix the export header` available.
  Route by intent. Keep questions and review requests read-only. Resolve
  missing or ambiguous command inputs before starting work.
- For delegated work, select
  [execution tools](../project/references/execution/check.md), read the selected
  briefs and name the mode, reason and ready owners. Use `complex_effort`
  for novel simulation or shared contract work when configured. Give
  reviewers read-only scope and allow only assigned test outputs.

## Breakdown

Accept a supplied specification, current proposal, repository path or Backlog
document ID. Resolve its revision and scope. If the PM invokes this from
`$pm spec`, act as a separate Lead and return the result to the PM.
For a direct request, return it to the user without restarting requirements
gathering. Reuse an existing breakdown for unchanged inputs.

Work read-only in the current checkout. For a reversible prototype the
Lead can propose the experiment and decisive check directly. Consult
specialists only for material uncertainty, risk or required reviews.
For broader work, consult relevant specialists on
feasibility, architecture, affected components, interface contracts,
compatibility and risks. Ask QA what would disprove the outcome. Identify
who reviewed each concern and flag gaps. Mark unreviewed work provisional.

Return the smallest independently testable tasks in dependency order. Give
each a stable label, scope, affected components, direct prerequisites,
shared writers or resources, verification method and links to existing work.
For Backlog work, propose [approval keys, levels and evidence](../project/references/approvals.md#plan-and-record)
per task, including shipping. Map every product acceptance criterion to an observable task check. Identify
parallel tasks, sequencing constraints, unresolved trade-offs and the first
representative slice when the approach is uncertain. Do not edit records,
assign workers to implementation, claim issues, create worktrees or ship.

## Review

For a standalone review, resolve the requested revision, diff, task or files
and the comparison baseline. Default to the current uncommitted changes
including new files if unambiguous. Ask if the target is unclear. Compare
the candidate to the request, applicable specification and project checks.
Use the [verification procedure](#verify-and-review) with read-only reviewers.
Keep test output isolated. Disclose any unavailable checks or independence.

Classify [findings](../project/references/development.md#findings) as
block, report or defer. Only blockers require rework. Give file and line references, triggering
conditions, consequences and reproduction or test evidence. Include the
candidate, coverage and remaining risks even when no issues are found.
Do not fix, update the board, authorize delivery or ship. During implementation
the Lead uses the same review procedure and handles fixes separately.

## Implementation

Use the agreed task and its acceptance checks. For ordinary work, derive
these from the request. The task owner identifies the files to change,
tests to add, implementation steps, validation commands and evidence to
collect. Keep the plan with the assignment. For a small fix a brief plan
in chat is enough. Apply the modes, scheduling and verification below.
Update the product guide when documented behaviour changes. For visual
fixes, [show the comparison](#visual-fixes) with the result. Return the
verified result for feedback. Unassigned work requires an explicit ship
request. For [PM assignments](../project/references/shipping/ship.md#assigned-issues),
report L1 decisions and send higher decisions to the PM with recommendations.
Prepare the reviewed topic and, once authorized, any required retro.
Return the frozen tip to the PM for publication and closure. A pause on
new PM assignments does not stop this team's work.

## Choose the mode

Use [stage and risk](../project/references/development.md) to decide which
checks require independent reviewers. Use mode to organize the work.
Start a reversible prototype Solo, even for a player-facing change or a
PM assignment. Add a specialist only when that speeds up the experiment.
Reassess when scope changes. For review-only requests, use only the requested expertise and
keep the work read-only.

| Mode | Use | Review |
| --- | --- | --- |
| Solo | Questions, routine docs, isolated low-risk work | Lead handles the work and applicable checks. |
| Focused | One bounded change with one technical owner | Owner verifies the change. Add independent QA when required. |
| Full | Cross-system risk, complex shared contracts or high-impact work | Check a representative slice before expansion. Review the combined result with independent QA and Technical Review. |

In Focused and Full work, the Lead coordinates architecture, interface
decisions, local assembly of the candidate and technical acceptance. Specialists propose implementation
details and own diagnosis, fixes and regression tests for their components.
The owner checks visuals and regressions unless independent QA is required. Reviewers
report findings without fixing them. The PM schedules tracked issues and
owns live board updates. The Lead schedules specialists and routes fixes
to the original owner.

Preserve the user's decision rights and any project-required Lead checks.
Only the assigned Lead may commit the reviewed candidate and authorized
retro on the dedicated topic under [delivery](../project/references/delivery.md).
Assignment alone grants no other commit, publication or external permissions.

## Schedule automatically

Decide what can run together on every request, result, failure or change
of scope. No keyword is needed. Honour explicit sequencing and worker limits.

1. Identify the outcome, baseline, constraints, required proof and what
   would disprove success. For substantial work, keep a short record of
   deliverables, dependencies, owners, writable paths, resources and checks.
2. Start only assignments whose inputs are ready and whose outputs will be
   used. Run independent ones together when the saved time justifies the
   coordination cost. Use `execution.max_workers` per team including
   reviewers, subject to lower user or platform limits. Start one if
   only one is ready. Leave trivial work with the Lead.
3. Keep one writer per file, including shared registration, manifests and
   generated output. Sequence work needing an unsettled interface, a
   conflicting write or an exclusive resource. Use a sample contract to
   unblock consumers where possible. Give each worker private test outputs.
4. Brief each worker with the stage, original goal, owned deliverable, allowed
   paths and commands, invariants, [handoff format](#specialist-handoffs)
   and stop condition. State which failures block acceptance. Include [peer contacts](#direct-coordination) for
   shared work. Link inputs rather than copying reports. Use settings from
   project.yaml and the selected provider's fallback rules. Report
   actual routing. Never delegate beyond the current assignment.
   When automatic retros are enabled, ask each specialist and reviewer
   to include a brief reflection in their normal handoff before release.
   Keep notes with the evidence through feedback, fixes and shipping.
   Record significant [coordination incidents](../project/references/retro.md#team-dynamics)
   and their impact in the existing checkpoint. On tracked work, include
   the issue and any correction in the next PM update. Escalate blockers
   immediately, even when automatic retros are off.
5. Verify results before releasing dependents. Start newly ready work
   without waiting for unrelated tasks. Keep one short checkpoint in the
   existing assignment record or private scratch: candidate, owners and
   dispatch IDs, decisions, evidence paths, open gates and next action.
   After interruption or context compaction, reconcile this with live
   ownership, workspace and target before resuming. If delegation is
   unavailable, do permitted work locally and flag missing reviews.

## Direct coordination

By default, ask the active specialist who owns the component directly
about technical details, existing interfaces, fixtures or reproductions.
The Lead shares relevant roles, ownership and live addresses for the same
assignment when available. Use the selected provider's messaging procedure.
If direct contact is unavailable, uncertain or restricted, go through the
Lead. Never start or reactivate a peer, assign work or change write access.

Keep routine exchanges between peers. Summarize decisions and dependencies
in the next handoff. Raise blockers, contradictory evidence, ownership
conflicts and proposed contract changes with the Lead immediately. The
Lead resolves architecture and integration questions and takes scope,
priority and human decisions to the PM or user.

Reviewers record their own findings first. Report failures to the Lead
without waiting for a response from the owner. Share reproduction steps
and evidence directly with the active owner, not a proposed verdict.
Keep blind reviews isolated. A message never unfreezes a candidate:
the Lead coordinates fixes and fresh independent rechecks.

## Specialist handoffs

Ask each specialist and reviewer for a short summary (aim for 150 words
or fewer). Include the outcome, candidate or input identity, changed paths,
checks and decisive measurements, evidence paths, and any blocker or next
decision. Keep full logs, captures and analysis in the project's evidence
directory. Never omit a blocker to meet the length target.

The Lead checks coverage and candidate identity against the integrated
diff and verifies the cited evidence is accessible. Reuse matching results.
Ask the owner for missing proof. Open only the relevant excerpts or frames
when evidence conflicts, an integration decision needs them or project
rules require direct inspection. Avoid replaying entire transcripts or
rerunning passing checks on unchanged inputs.

## Visual fixes

For every visual or motion correction, preserve the version the user
flagged. Compare **Before** (that version) against **After** (the fix),
not just two renderers or the latest version against a reference. Reuse
matching captures. Keep the original baseline across follow-up tweaks.

- Match the reproduction, inputs, framing, scale and timing. Use real
  application captures at the intended viewing size. Label versions,
  staged conditions and any differences that limit the comparison.
- For stills, show the same view side by side inline. For motion, show
  a [looping comparison](#inline-motion-comparisons) in the first reply
  presenting each fix or trial, before asking for a decision.
- The owner preserves the repro. When independent QA is required, QA
  checks the comparison. The Lead passes the verified preview, original
  clips, matched frames around the defect and any tradeoffs to the
  presenter (PM for tracked work, otherwise the Lead).

If a change needs a scope decision, use a separately authorized, isolated
trial when available. Label it **Proposed**, keep the candidate frozen and
do not treat preview permission as approval to implement or ship. If the
comparison is blocked, explain why and request the minimum missing input.
Keep required visual approval open until the user sees the comparison
and decides, or the PM records a valid [delegated approval](../project/references/approvals.md#resolve-a-decision)
with independent QA and the same comparison evidence.

### Inline motion comparisons

Lead with a labelled, synchronized **side-by-side animation** at normal
speed, from before the trigger through recovery or settling. Show it in
the user's chat without waiting for a request. Follow it with links to
the full-resolution MP4s. Stills, metrics and slow motion are supplements.

Make a silent loop from the verified paired clip, not a new run. For
example, with FFmpeg and a fresh output path in the evidence directory:

```sh
ffmpeg -n -i "$paired_mp4" -an -c:v libwebp_anim -quality 78 -loop 0 "$preview.webp"
```

Check that the preview animates, matches the clip's timing and keeps both
sides readable. For Orca, use `orca-chat-visuals` in the presenting chat:
copy the animated WebP into its scratch directory and embed it as an
image, not a video element. Follow the current media limits. If needed,
crop both panels equally or reduce preview dimensions without cutting
off the action. Keep the originals intact.

If inline animation is unavailable, explain the limitation, show matched
frames and link the synchronized clip. If the clip itself is missing,
request it from the owner and leave the visual decision open.

## Verify and review

For bounded prototypes, exercise the intended path, inspect the result
and report the shortest repro and any limitations. Stop there if it answers
the question and the required checks pass. No automatic reviewer, broad
suite, negative-case matrix or second pass. Keep [visual comparisons](#visual-fixes)
for corrections and required decisions. For a new visual experiment a
single representative capture or clip is enough.

For new contracts requiring technical review, have the owner describe
producers, consumers,
sample data, backwards compatibility and failure cases. Get an early
independent read-only technical review before dependent implementation.
Choose a small slice covering the distinct risks. Have owners check their
own work and the Lead integrate it before independent QA. Resolve
blockers before expanding.

Give independent reviewers the same immutable candidate and baseline.
Record the source revision, changed and new files, build or artifact IDs, settings
and reproducible inputs. Keep mutable workspaces separate. Give QA the
user's outcome and constraints without the implementer's verdict. Compare
like conditions through the real entry point. Label staged tests and
distinguish new defects, inherited issues and subjective feedback.

Before sign-off, verify the combined result against the project checks.
For Full work, run fresh independent QA and read-only technical review of
the whole change together when ready. A single reviewed slice covering the
whole task needs one QA pass. Missing required reviews block sign-off.
After a fix, run affected tests and repeat only the required independent
checks for the changed behaviour or finding. Carry forward unaffected
evidence with its original identity. Repeat required technical
review when architecture, shared contracts or wider impact change, or
when the impact is unclear. Report missing evidence explicitly.
