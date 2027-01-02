# Ship

Implementation shipment requires an explicit user request unless the
[verified task policy](#auto-ship) below applies. Accept standalone `ship`
case-insensitively in an active team chat. Setup, discussion, completion
and worker reports alone never authorize publication or a retrospective.
Explicit plan approval by the [verified approver](../project.md#specification-approval) in
`$pm spec` authorizes shipping only the approved planning files
(specifications, tasks, milestone and agreed roadmap updates) without a
retrospective; it never authorizes implementation edits or code shipment.
An explicit [PM retrospective](../retro.md#deliver-a-pm-report) authorizes
only its own report under the selected strategy.
Respect the project's approver and stricter rules.
Stop immediately for disabled or missing policy. For assigned work only
the assigned Lead may ship. Follow [delivery](../delivery.md) as well.

## Auto-ship

For PM-assigned Backlog issues only, `shipping.authorization` can be
`after-verification` (standing instruction) or `levels` (a separate
[issue decision](../approvals.md) for shipment). Either must be explicitly agreed by the user,
published on the trusted target and recorded with the assignment. A local
edit cannot authorize itself. Keep other implementation work and changes
to shipping authority on explicit shipping.
Honour holds, revocations and stricter project rules immediately.

1. The PM checks the exact candidate, all acceptance criteria, required
   tests, independent reviews and every required non-shipping approval
   (including visual sign-off). Missing evidence, open questions, blockers
   or changed inputs stop delivery. Never infer human approval from automation.
2. Record **Awaiting Ship** on the primary board. With `after-verification`
   confirm immediately. With `levels`, first resolve and record `ship` at its
   approved level. Wait here if necessary. A human can explicitly approve
   the exact issue and candidate without a boost. Return the verified task ID,
   owner, candidate commit, latest board revision, target, policy fingerprint
   and applicable receipts to the original Lead. For `levels`, include the
   live grant ID, expiry and highest level relied on for PM decisions. This confirms
   verification and authority, not a new user instruction.
3. Only that Lead may proceed, once, after matching the confirmation to the
   live assignment and fetched policy under the integration lock. Invalidate
   stale confirmations; reconcile changes, recheck affected evidence and
   get a fresh PM confirmation. On retry, verify existing delivery first.
4. With `levels`, the PM before confirmation and the Lead under the lock
   immediately before each implementation topic or base push must independently
   recheck the grant using [the helper](../approvals.md#resolve-a-decision).
   Match the confirmation's ID, not a newly read substitute. Use the highest
   required level approved by the PM (1 for a Lead/human-only set), excluding
   direct human approvals. For L4 check the positive recommendations for all
   automatic decisions. Reset, replacement, expiry, drift or missing evidence
   stops pending publication; refresh affected delegated approvals with the
   PM before retrying. Do not undo an already published integration: finish
   only its authorized record, synchronization and cleanup.

## Delivery checks

1. Verify the [agreed destination](../project.md#reviewed-inputs), fetch
   when applicable and check current branch, upstream, relevant worktrees,
   tip, proposed commits and all changes including new files. Check writers
   have stopped. Block on unrelated outgoing work, detached HEAD, uncertain
   scope, destination or ownership, conflicts, protections or failed checks.
2. Reuse passing evidence for identical inputs. Verify changed inputs and
   the actual outgoing diff. Resolve defects and recheck any changes
   from user feedback. Follow only the selected procedure. Preserve unrelated
   staged and unstaged changes. Commit only authorized work. Never force-push.
3. For `$team` work that qualifies under `retros.after_ship`, run the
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
- **direct-merge** — Commit, then push the topic if distinct from the base.
  Hold the integration lock. Fetch again, verify the recorded tips and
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
exclusive `flock` on the configured filename (default `dlip-ship.lock`)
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
In manual mode keep the brief conversational review for substantial team
work. In either case, surface at most two improvements in chat when a
concrete incident shows recurring cost or a serious failure. Always
disclose unresolved defects and risks. Suggestions never authorize changes,
tickets or publication.
