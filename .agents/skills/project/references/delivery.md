# Deliver an assigned issue

Confirm [project policy](project.md) and the [Backlog procedure](issues/backlog.md).
Only the PM-assigned Lead may delegate implementation. Only the PM publishes. Stop if the backend is disabled.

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
   Match the [approval list](approvals.md) to the assignment.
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

## Prepare the reviewed candidate

Bring in the latest target without rewriting history. Coordinate one
writer per file. Verify changes against the assigned outcome and existing
behaviour. Update the [product guide](spec.md#product-guide) with implemented behaviour.
Keep proposed work and other tasks out of the implementation diff.
If requirements change, pause affected work, send the question through
the PM and resume only against the reviewed revision.

When owner checks pass, send the PM the integrated candidate revision and
evidence for [In Review](issues/backlog.md#reconcile-progress). Apply
[stage and risk](development.md) to [team review](../../team/SKILL.md#verify-and-review).
For a bounded prototype the Lead can check the candidate directly; the PM
checks the evidence and decisions. Never call owner checks independent QA.
Run all required reviews on the same candidate. Separate advisory notes
from blockers. Send blocking findings, invalidated checks and user
rework requests to the PM for **In Progress**. Fix with the same owners
and resubmit the revised candidate. Only the PM records review transitions.
Check the combined candidate, preserve evidence and distinguish staged
checks from observed behaviour. After fixes or target changes repeat the
invalidated checks and retain still-valid results. Report checked criteria,
remaining gaps, risks, candidate revision and evidence to the PM. Include
the shipment recommendation and decision evidence for the exact candidate.
A dispatch pause does not stop this assignment.

## Integrate and report

**Lead:** Commit only reviewed work on the assigned topic. Return the
candidate, branch, worktree, task and document revisions, checks and risks.
If no report is due, include the skip reason and final tip now. Otherwise
prepare the [team retro](retro.md#after-shipping) locally in the same session
after the PM records the ship decision, then return the report path and
final tip. In either case confirm the implementation ID and that all writers stopped. Keep the
checkout available for the PM. Never publish, merge into the base, take the
primary record or perform cleanup. On rework, resume only at the PM's request.

**PM:** Retain sole ownership of the primary board. Follow [assigned issue
shipping](shipping/ship.md#assigned-issues) with the recorded implementation
checkout. Match the final topic to the reviewed commit plus only the
authorized retro. Stop on unexpected changes or competing writers. Resolve
conflicts or invalidated reviews with the original Lead, not by making
implementation fixes yourself. Never overwrite other task edits.

After verifying the delivered change and any retro on the trusted target,
use the latest primary task revision to record integration ID, evidence,
checked criteria and final summary. Mark **Done** only after all required
checks and delivery pass. Never force completion. Under the same integration lock, commit only
the task record, publish the closure and verify it on the target. Synchronize
the original topic and primary. Keep unrelated board changes intact. An open
PR or topic push is not completion.

Report the Backlog ID, task and document revisions, owner, worktree, topic,
implementation and integration commits, retro, closure revision, evidence
and remaining risks. On interruption reconcile remote results first, then
resume only missing steps. Never repeat a successful integration. Notify the
Lead and [clean up](../../pm/SKILL.md#cleanup-after-delivery) only after verification.
