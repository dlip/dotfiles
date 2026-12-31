# Ship

Only an explicit user request authorizes shipment. Accept standalone `ship`
case-insensitively in an active team chat. Setup, discussion, design
approval, completion and worker reports trigger neither publication nor
the retrospective. Respect the project's approver and stricter rules.
Stop immediately for disabled or missing policy. For assigned work only
the assigned Lead may ship. Follow [delivery](../delivery.md) as well.

1. Verify the [agreed destination](../project.md#reviewed-inputs), fetch
   when applicable and check current branch, upstream, relevant worktrees,
   tip, proposed commits and all changes including new files. Check writers
   have stopped. Block on unrelated outgoing work, detached HEAD, uncertain
   scope, destination or ownership, conflicts, protections or failed checks.
2. Reuse passing evidence for identical inputs. Verify changed inputs and
   the actual outgoing diff. Run the retrospective below for substantial
   work. Follow only the selected procedure. Preserve unrelated staged and
   unstaged changes and commit only authorized work. Never force-push.
3. Reconcile remote results before any retry, resume only missing steps
   and report commit, branch or PR, working tree, checks and gaps.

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

## Automatic self-review on a ship request

The Lead reviews the work being shipped once it knows the scope.
Include Full work and any other large or complex effort, including Solo
work that grew through repeated fixes, risky integration or costly manual
steps. Review the whole outgoing change once, even across sessions.
Skip routine changes and avoid repeating the review on an unchanged retry.
Keep normal implementation checks and independent reviews on their usual
schedule.

Use the task record, actual diff and evidence. Check the outcome against
the original request, then look for repeated effort, late discoveries,
avoidable waiting, overlapping ownership, redundant reviews and checks
that missed a real failure. Handle actual defects under the project's
shipping rules. Always disclose unresolved defects, risks and verification gaps.

Surface at most two improvement suggestions, only when a concrete incident
or measurement points to a substantial recurring saving or prevents a
serious repeat failure. For each, give the evidence, underlying cause,
smallest useful change and a way to measure the benefit. Label estimates.
Include worthwhile suggestions in the ship result without delaying the
agreed procedure. If nothing clears that bar, omit the retrospective entirely.

This is a Lead step. It needs no separate prompt, extra worker or
scheduled job. Only an explicit [retro command](../retro.md) saves a report.
Suggestions do not authorize extra work.
Leave process changes, new tickets and edits to shared instructions for
the user to request.
