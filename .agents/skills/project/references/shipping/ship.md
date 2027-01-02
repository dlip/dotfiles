# Ship

Implementation shipment requires an explicit user request unless the
[assigned issue procedure](#assigned-issues) below applies. Accept standalone `ship`
case-insensitively in an active team chat. Setup, discussion, completion
and worker reports alone never authorize publication or a retrospective.
The [user’s explicit plan approval](../project.md#specification-approval) in
`$pm spec` authorizes shipping only the approved planning files
(specifications, tasks, milestone and agreed roadmap updates) without a
retrospective; it never authorizes implementation edits or code shipment.
An explicit [PM retrospective](../retro.md#deliver-a-pm-report) authorizes
only its own report under the selected strategy.
Respect stricter project rules.
Stop immediately for disabled or missing policy. For assigned work only
the PM may publish. Follow [delivery](../delivery.md) as well.

## Assigned issues

For PM-assigned Backlog work, shipment is an [issue decision](../approvals.md).
Use the approved ship level and published project guidance. A local edit
cannot authorize itself. Delegation requires a trusted direct-merge target,
an approved baseline and isolated worktrees. Otherwise
require the user's explicit ship decision. Changes to shipping authority
always require an explicit user request.
Honour holds, revocations and stricter project rules immediately.

1. The PM checks the exact candidate against all acceptance criteria,
   required tests, [applicable independent reviews](../development.md)
   and non-shipping approvals, including visual sign-off. Stop on missing
   required proof, open acceptance questions, blockers or unresolved
   authority or evidence changes. Editorial changes and advisory notes
   alone do not block. Never infer human approval from automation.
2. Resolve and record `ship` at its agreed level in **In Review**. Move
   to **Awaiting Ship** only when authorization is outstanding. A human
   can approve the exact issue and candidate without a boost. Record task
   and board revisions, owner, candidate, target, reviewed inputs, decision
   receipts and any grant ID, expiry and level used. If the check fails,
   keep review open or return to implementation for rework.
3. If required, the PM requests local [retro preparation](../retro.md#after-shipping)
   from the original Lead. Verify the frozen handoff in either case. Do not hold
   the integration lock while waiting for a reply or running the retro helper.
   Once all writers have stopped, the PM takes the lock and rechecks the
   live assignment, target, approved task and document revisions, prerequisites,
   outgoing diff, approval receipts, reviewed inputs and handoff. Only the
   PM may push the topic, integrate into the base, publish or close the task.
4. For delegated approvals the PM rechecks the [live grant](../approvals.md#resolve-a-decision)
   immediately before **each** implementation topic or base push. Use
   `check <highest-required-PM-level> --grant <recorded-id> --verification <reviewed-hash>`
   with the original grant ID and the `verification` fingerprint from the
   reviewed evidence, not a fresh value substituted at push time. Use 1
   for a Lead-only set; exclude direct human decisions. At L4 require a
   verified positive recommendation for each automatic decision and pass
   `--positive`. A helper result alone is not approval.
   Reset, replacement, expiry, authority drift or missing evidence stops
   pending publication. Reassess [changed checks](../project.md#reviewed-inputs)
   and refresh affected receipts. On any retry verify existing delivery
   first. After published integration finish only the authorized closure,
   synchronization and cleanup; do not republish.

## Delivery checks

1. Verify the [agreed destination](../project.md#reviewed-inputs), fetch
   when applicable and check current branch, upstream, relevant worktrees,
   tip, proposed commits and all changes including new files. Check writers
   have stopped. Block on unrelated outgoing work, detached HEAD, uncertain
   scope, destination or ownership, conflicts, protections or failed required checks.
2. Reuse passing evidence for identical inputs. Verify changed inputs and
   the actual outgoing diff. Resolve blockers and recheck any changes
   from user feedback. Follow only the selected procedure. Preserve unrelated
   staged and unstaged changes. Commit only authorized work. Never force-push.
3. For `$team` work requiring a report by policy or explicit agreement,
   the Lead runs the
   [team retro step](../retro.md#after-shipping) on the feature's worktree
   before pushing or integrating so `retros/team-<key>.md` is committed on
   the feature branch and ships with the feature. Adding `retros/` does not
   invalidate verified implementation checks.
4. Reconcile remote results before any retry, resume only missing steps
   and report commit, branch or PR, working tree, checks, retro path and gaps.

## Strategies

- **branch** — Commit and push only the verified current branch to the
  configured remote. Verify the exact remote ref equals HEAD. Respect the
  project's policy for pushing the base. Stop there.
- **pull-request** — Push the approved source branch. Look up an open request
  by destination repository, base and exact source repository and branch.
  Return an existing match. Create a PR only on confirmed absence with the
  agreed draft status. On uncertainty verify before retrying. Leave it open.
- **custom** — Follow only the procedure, checks and stopping point recorded
  in project guidance.
- **direct-merge** — Hold the integration lock before any push. Use the
  frozen topic for assigned work. Push the verified topic if distinct from
  the base. Fetch again, verify the recorded tips and
  ownership, integrate into the latest remote base preserving ancestry and
  fast-forwarding when possible. Verify the actual combined result, rerun
  invalidated checks and push the base directly. If the target advances,
  restart integration against its latest tip. Never overwrite a moved topic.
  Verify the remote result and fast-forward local base. For assigned work
  finish authorized issue closure under the same lock. Fast-forward and
  synchronize the original topic with the final published tip and leave the
  original branch checked out. Verify all expected tips before reporting.

## Integration lock

Serialize integration, task-only closure and PM cleanup using the same
exclusive `flock` on `dlip-ship.lock`
under `git rev-parse --path-format=absolute --git-common-dir`. Hold it in
one process through the protected operation. On interruption reacquire and
reverify all inputs. Stop if serialization cannot be guaranteed.

## After shipping

For work led through `$team`, the [team retro policy](../retro.md#after-shipping)
runs in the original session and worktree so the report is committed on the
feature branch and ships with the feature. Report the saved retro path (or
why it was skipped) alongside the delivery receipt before cleanup. Never
start an automatic team retro for ordinary chats or PM-only work.

Summarize the saved report once. Do not repeat the analysis on retry.
In manual mode follow the [stage](../development.md) for informal feedback.
In either case, surface at most two improvements in chat when a
concrete incident shows recurring cost or a serious failure. Always
disclose unresolved defects and risks. Suggestions never authorize changes,
tickets or publication.
