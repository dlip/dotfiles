---
name: overseer
description: "Use $overseer run to launch feature teams in Orca and clean up their merged worktrees. Use $overseer status for a read-only summary."
---

# Launch and clean up feature teams

Operate from the project's primary Orca chat. Read the local policy in
`../team/SKILL.md` and load `orca skills get orchestration` once per
session. Use the configured trusted remote, base and agent. Without
Orca supervision, report the limitation and preserve the workspaces.

Your responsibilities end at launch and cleanup. Leave priorities,
prerequisites, implementation decisions, fixes, review and merges to
the user and the relevant skills. Relay questions and blockers. Never
make product decisions for a team. Status requests have no side effects.

## $overseer run

1. Resume one coordinator for this project. Inspect existing runs, tasks,
   dispatches and Orca worktrees before starting anything. Reuse the same
   run when possible. Never take over a live or unverifiable coordinator.
   Match by repository, feature slug, published revision and actual Orca
   identity. Reconcile finished tasks and pending cleanup first.
2. Fetch the configured remote. From the trusted primary checkout run
   `python3 .agents/skills/team/scripts/features.py REMOTE BASE`.
   Only consider the returned published designs from authorized publishers
   under the project's policy. Verify trust before starting any worker or
   setup hooks. Never treat Git author text as authorization. Ignore drafts,
   local-only branches, unrelated refs and merged tips. Report inspection
   errors. Reconcile already implemented branches with their original run.
   The priority prefix is only a namespace filter. Never rank branches,
   read dependency graphs or choose a base from a prerequisite.
3. Fill up to two active feature teams in discovery order. A team includes
   its specialists. Count existing starts and uncertain launches against
   capacity. Skip assigned slugs, duplicate refs and unresolved ownership.
   Use one named Orca task per feature. Record the branch, expected tip,
   repository and design commit in the task brief. Keep the run, task,
   dispatch, host and actual worktree identity from the receipt.
4. Use `orca orchestration worker-start --environment local` with the
   task, configured agent, `--worktree new-child --name <slug>` and
   `--base-branch <published-ref>` pointing at the fetched design branch.
   Give the worker the expected commit and require it to verify HEAD
   before any edits. Check the receipt and actual checkout. Orca can
   create a differently named local branch. The published ref is the
   delivery target. Never create a second checkout of an assigned feature.
   For a proven existing managed workspace use its exact selector without
   creation flags. Follow the installed parallel-start and recovery guides.
5. Explicitly assign the worker as feature coordinator. Request
   `$team implement <published-branch>` in that workspace, with the
   expected revision, project policy and completion evidence described
   in `../team/feature.md`. Allow it to coordinate its own specialists.
   Do not pass broader privileges. Follow receipt instructions and yield
   for Orca wake-ups. Never poll or inspect worker terminals.

On a user request or wake, reconcile and fill free slots again. A blocked
team reports its state, settles its assignment and keeps its workspace.
Relay an integration event to waiting teams via their original dispatch
within capacity. They decide whether to resume. Avoid repeated retries
on unchanged inputs. For other failures preserve the assignment and
report the blocker. Use `$overseer run` to resume after interruption or
discover new pushes when idle. No background watcher is installed.

## Cleanup after delivery

An Orca task finishing can mean it found a failure. Require the team's
merged result and independently check the exact identifiers before removal.

- Fetch and run from the trusted primary checkout with full commit IDs
  `python3 .agents/skills/team/scripts/features.py REMOTE BASE BRANCH --verify-merge DELIVERED INTEGRATION`.
  Require success and match the result to the team's evidence. A missing
  remote branch is acceptable only after a confirmed merge or on retry.
  Keep the workspace if the remote tip moved or the target history does
  not prove delivery, including after a squash. Preserve stacked designs.
- Match the recorded managed Git worktree, host, checkout and task again.
  Release settled owned workers following Orca's teardown guidance. Check
  helpers, other runs, terminals and user sessions. Keep shared, root,
  adopted or ambiguous workspaces. Check for dirty files, untracked work,
  valuable ignored files, submodule changes and unmerged local commits.
- From outside the worktree use `orca worktree rm --environment local
  --worktree <exact-selector> --json` with the project's archive hook
  policy. Check the receipt and confirm removal. Never force removal,
  override a failed hook or run host-wide cleanup.
- Delete only the recorded merged feature and temporary local branches.
  Check each tip against the fresh target first and use safe Git deletion.
  For the remote feature use a deletion guarded by an explicit lease on
  the verified tip. Never delete the target branch. Verify the final refs.
  If any check fails stop that cleanup, retain what remains and report it.
  On retry skip steps already verified. Report delivery separately from
  cleanup so a cleanup failure can never trigger fresh implementation.
