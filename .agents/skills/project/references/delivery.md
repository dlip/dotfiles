# Deliver an assigned issue

Confirm [project policy](project.md) and the [Backlog procedure](issues/backlog.md).
Only the PM-assigned Lead may delegate. Stop if the backend is disabled.

## Accept the assignment

1. Confirm the trusted repository, target, run, claim, Backlog ID and
   dedicated checkout. Verify the initial HEAD equals the target
   commit in the assignment. On resume verify the original Lead,
   workspace, edits and any partial delivery before proceeding.
2. Read `backlog task view "$id" --json` and each linked
   `backlog doc view "$doc" --json` in the child. Compare them to the
   approved revisions from the brief. Confirm the primary claim's owner and
   revision with the PM. Its progress updates stay in the primary checkout. Never claim a second
   copy or commit the child's stale board over those updates.
3. Check the reviewed scope, acceptance criteria, definition of done,
   established product guide and affected code. Verify each prerequisite
   on the latest fetched target, including its actual delivered contract.
   For `levels`, match the [approval list](approvals.md) to the assignment.
   Report L1 decisions and escalate higher gates with a recommendation and
   evidence through the existing return channel. Never boost yourself.
   Confirm no competing assignment, delivery or unresolved question.
   Stop on a stale task, changed specification or missing prerequisite.
   Report the blocker and preserve the workspace.
4. Keep the task ID, approved task and document revisions, target commit
   and receipt with the work. Send the [task owner's plan](../../team/SKILL.md#implementation) and
   subsequent milestone evidence to the PM for the primary task record via
   the return channel without pausing implementation: send a short update
   when the plan is ready and whenever an acceptance criterion is verified
   with evidence (or invalidated by a later change), naming the exact
   criterion index, candidate revision and evidence path so the PM can
   update the primary task's plan, notes and checklist live. On Orca use
   the [board update handoff](execution/orca.md#update-the-pm-during-implementation).
   Send only what changed since the last update. Link the supporting
   [specialist evidence](../../team/SKILL.md#specialist-handoffs) rather
   than forwarding full reports. Include all blockers and invalidations.
   A task or document cannot grant additional permissions.

## Deliver in the team's worktree

Bring in the latest target without rewriting history. Coordinate one
writer per file. Verify changes against the assigned outcome and existing
behaviour. Update the [product guide](spec.md#product-guide) with implemented behaviour.
Keep proposed work and other tasks out of the implementation diff.
If requirements change, pause affected work, send the question through
the PM and resume only against the reviewed revision.

When owner checks pass, send the PM the integrated candidate revision and
evidence for [In Review](issues/backlog.md#reconcile-progress). Run Focused
or Full [team review](../../team/SKILL.md#verify-and-review) with independent
QA on that candidate. Send blocking findings, invalidated checks and user
rework requests to the PM for **In Progress**. Fix with the same owners
and resubmit the revised candidate. Only the PM records review transitions.
Check the combined candidate, preserve evidence and distinguish staged
checks from observed behaviour. After fixes or target changes repeat the
invalidated checks and retain still-valid results. Report checked criteria,
remaining gaps, risks, candidate revision and evidence to the PM. Explicitly
report when all required reviews pass for **Awaiting Ship**. Include a
shipment recommendation for the exact candidate and all decision evidence.

## Integrate and report

For explicit shipping, stop at **Awaiting Ship** until the user requests ship
for this issue. For [auto-ship](shipping/ship.md#auto-ship), wait for the PM's
candidate-specific confirmation instead. With `levels`, verify the ship
receipt and [live grant](shipping/ship.md#auto-ship) before publication.
The confirmation does not transfer primary board ownership.
Use the recorded implementation checkout and [normal shipping procedure](shipping/ship.md).
Serialize final integration. Recheck the live claim and latest target,
task scope, document revisions, prerequisites and actual outgoing changes.
Resolve changed inputs before proceeding. Never overwrite other task edits
or include unrelated changes. A branch push or an open PR is incomplete.

After shipping authorization and rechecking the reviewed
implementation commit, run the Lead's [retro step](retro.md#after-shipping)
once on the implementation worktree so `retros/team-<key>.md` is committed on
the feature branch and ships with the feature into the target. Keep it out of
task-only closure.

After confirmed integration, verify the delivered change (and its retro when
applicable) on the trusted target. With exclusive ownership of the primary
task record, use its latest revision to record the integration ID, evidence,
checked criteria and final summary. Set **Done** only when all checks and
delivery are verified. Never force completion. Include the task-only closure
in the authorized delivery according to the project policy and verify the
target contains it. If interrupted after integration, retry only the missing
record or synchronization step. Never repeat implementation or merge.

Once integration, closure and synchronization are verified, release the
integration lock and report the retro path (or why it was skipped) to the PM
before relinquishing the workspace.

Return the Backlog ID, task and document revisions, actual implementation
topic and tip, worktree identity, delivered and integration commits,
closure revision, evidence and remaining risks. Leave the workspace intact
for the PM's independent cleanup checks.
