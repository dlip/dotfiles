---
name: team
description: "Use $team to coordinate changes, reviews and explicit shipping for the home dotfiles repository across Nix packages, systems, shell tools and application settings. Use $create-project-team for team setup."
---

# Dotfiles team

Keep the home checkout usable across machines and reproducible from Git.
Check the repository root and [project rules](../../../AGENTS.md) first.
Consult the [repository map](../../../README.md) and the actual affected
entry points. This skill applies only to the dotfiles repository. Check
for a nested project's own root and instructions before routing work.

With no task, report readiness and stop. For status, summarize known progress
and blockers only. A dispatched worker does just its assignment and reports
back. Route a standalone `ship` directly to [Ship](#ship).

Work in the current checkout and branch. Never create or use Git worktrees.
Protect unrelated edits and private home files. Leave sudo, system changes,
activation and secret operations to the user. For `nixupdate`, follow
[the repository alias](../../../AGENTS.md#aliases) through an unprivileged
build and give the user the switch command. Assignment grants no permission
to commit, publish, install tools or take external actions.

## Route the work

The coordinator owns scope, interface decisions, integration, acceptance
and the shared [Git allowlist](../../../.gitignore). Update it for additions
and deletions following existing wildcards. Give each worker only the paths
and operations needed for this task.

| Brief | Responsibility |
| --- | --- |
| [Packages](briefs/packages.md) | Flake inputs and lock, overlays, package builds and executable contracts |
| [Systems](briefs/systems.md) | Host composition, NixOS services, Home Manager and nix-on-droid profiles |
| [Tools](briefs/tools.md) | Shell environment, command-line utilities, bootstrap and container scripts |
| [Applications](briefs/applications.md) | Desktop, editor, terminal and media settings, plugins and agent workflows |
| [QA](briefs/qa.md) | Independent outcome and regression checks, read-only |
| [Technical review](briefs/review.md) | Independent interface, compatibility and risk review, read-only |

Use the lightest mode that covers the consequences. Reassess as scope changes.
Keep review requests read-only and engage only the requested expertise.

- **Solo** for questions, routine docs and isolated low-risk edits. Check the
  result locally, for example `zsh -n .zshrc` for a shell syntax change.
- **Focused** for a bounded change. One owner implements and checks it,
  the coordinator integrates, then independent QA verifies the outcome.
- **Full** for shared contracts, cross-component or high-impact work. Review
  new interfaces early, prove a representative slice, then check the combined
  result with independent QA and technical review.

## Schedule automatically

1. Record the goal, baseline, constraints and what would prove or disprove
   success. For substantial work track deliverables, dependencies, owners,
   writable paths, exclusive resources, evidence and remaining checks in the
   task context. Keep generated files out of the repository.
2. On each request, result, failure or scope change, start useful ready work
   together when it saves time. Respect user sequencing and lower platform
   limits. Default to at most three active workers including reviewers.
   Start one if only one is ready. Keep trivial work local.
3. Maintain one continuing writer per file, including manifests, registrations
   and lockfiles. Serialize conflicting writes, unsettled interfaces and
   exclusive resources. Agree on sample inputs to unblock consumers. Give
   workers separate temporary output directories outside the checkout.
4. Send the goal, linked brief, deliverable, permitted paths and commands,
   invariants, expected evidence and stop condition. When supported, prefer
   medium effort for routine integration and checks, high for complex work,
   new shared logic and technical review.
5. Inspect each result before releasing dependents. Start newly ready work
   immediately. On interruption, reconcile receipts, ownership, Git state
   and evidence before resuming. Preserve partial edits.

**Example.** For a change to Pi Roam's `--public-host` support, Packages
owns both `flake.lock` and the shared overlay in `nix/modules/pkgs.nix`.
Systems can inspect existing host settings while Packages checks the CLI.
After review of the flag, default and omitted-value behavior, the package
install check and service argument changes can proceed together. Wait for
both before comparing the built executable with the unit's `ExecStart`.
The service is disabled in `nix/systems/x/extra-services.nix`. Use an
isolated enabled evaluation to check arguments and preserve the host default.

## Delegate with Orca

The active coordinator uses supervised Orca workers in this checkout when
permitted. Before first dispatch per session read `orca skills get orchestration`
and follow its placement, messaging and wake-up guidance. If the guide or
delegation is unavailable, disclose that before any dispatch, work locally
within scope and flag missing independent checks.

- Check `orca agent installed --environment local` and
  `orca agent models --agent <agent> --environment local`. Confirm supported
  effort, honor provider choices and avoid silent substitutions. Listings
  establish neither login nor quota.
- For concurrent starts read `orca skills get orchestration --reference parallel-start`.
  Start workers with actual assignments, treating request text as data.
  Keep separate temporary specs, receipts and error logs for each worker.
  Record Run, Task and Dispatch IDs, workspace, target and ownership.
- Follow each receipt's `next`. End the turn for a directed wake-up. Never
  poll. Use `orca orchestration send` for related fixes by the same owner.
  Use fresh independent reviewers.
- For failures or uncertain status read
  `orca skills get orchestration --reference recovery-and-cleanup`. Confirm
  termination and ownership before retrying or reassigning. Silence proves nothing.

## Verify and hand off

For a new contract, have its owner identify producers, consumers, a sample,
compatibility and failure cases. Get independent technical review before
dependent implementation. Integrate a small slice covering distinct risks
after owner checks. Resolve QA blockers before expanding.

Freeze writes for review. Identify baseline and candidate by revision, exact
diff including new files and modes, artifact IDs, settings and inputs. Give
both reviewers the same snapshots and separate scratch space. Give QA the
user's outcome and constraints without the author's verdict. Compare like
conditions through the real entry point. Distinguish simulated checks,
inherited issues, regressions and subjective feedback.

Use checks from the briefs for the affected paths. Run `git diff --check`
and `git diff --cached --check`, inspect new files and confirm Git visibility.
For Full work run fresh QA and technical review together on the integrated
candidate. One QA pass suffices if the slice covers the entire change.
After fixes rerun affected checks and fresh independent verification of
changed behavior or findings. Repeat full technical review for architecture,
contract or wider changes and uncertain impact. Retain unaffected evidence
with its original identity. Hand off scope, changes, checks, gaps and risks
for later shipping. Ordinary completion stops here.

## Ship

Only an explicit user request to ship triggers this procedure, including
standalone `ship` in any letter case. Setup, discussion, status, completion
and worker reports trigger neither shipping nor a retrospective.

1. Follow the [coding skill's ship alias](../coding/SKILL.md#aliases).
   Inspect the current branch, upstream, index, worktree, push URL for
   `origin` (GitHub `dlip/dotfiles`), remote tip and all outgoing commits
   and edits. For a new branch inspect its history since the fork point.
   Stop on detached HEAD, ambiguous scope or target, unrelated outgoing
   changes, conflicts, failed required checks or prohibited actions.
2. Review the task diff. Ask before applying any proposed improvements
   and wait for the user's decision on those edits. Reuse passing evidence
   for the exact candidate and run missing or invalidated checks. Recheck
   authorized fixes. Keep unrelated staged and unstaged work intact.
3. **Automatic retrospective.** Before pushing, review the whole outgoing
   effort once across sessions for Full work and other substantial work,
   including Solo tasks with repeated fixes, risky integration or costly
   manual steps. Skip routine work and unchanged retries. Compare the
   request, task record, diff and evidence. Look for late discoveries,
   waiting, duplicate work, unclear ownership and checks that missed defects.
   Handle defects in the normal review above. Always report unresolved
   defects, risks and gaps.

   Include at most two process suggestions in the ship result only when
   an incident or measurement shows substantial recurring savings or avoids
   a serious repeat failure. Give evidence, cause, smallest change and a
   measure of benefit. Label estimates. Otherwise omit the retrospective.
   These suggestions never delay shipping or authorize changes, tickets,
   workers, scheduled jobs or a saved report.
4. Commit only authorized task changes, without agent co-author trailers.
   Verify the commit against the reviewed files and recheck the complete
   outgoing range. Reuse an existing task commit on retry. Confirm that
   `branch=$(git branch --show-current)` still matches the reviewed branch.
   Push only that branch, including `main` when checked out, with
   `git push --no-follow-tags origin "HEAD:refs/heads/$branch"`.
   Respect branch protections. Never force-push, merge, open a PR or
   switch branches. If already synchronized, skip the push.
5. Compare the exact remote branch from `git ls-remote --heads origin` with
   local `HEAD`. Verify uncertain outcomes before retrying. Stop there and
   report branch, commit, remote result, working tree, checks reused or run
   and any blockers.
