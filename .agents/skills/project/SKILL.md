---
name: project
description: "Use $project to inspect a project, set its development stage, run setup to create or migrate its team and policies, or check the installation and dispatch prerequisites."
---

# Manage a project

Work from the target checkout. Resolve the nearest Git root, check its
manifest, instructions and working changes. A home dotfiles repository can
enclose other projects. Never fall back to its configuration for a nested
project. If the target is unclear, resolve ownership before writing.

- `$project` shows the [configuration](references/project.md),
  commands, development stage, team retro policy, vision, roadmap and any missing setup.
  Keep it read-only.
- `$project check` validates the configuration, briefs, issue backend,
  local tools and [execution capabilities](references/execution/check.md).
  Report the [stage](references/development.md), conflicting instructions,
  actual limits and missing prerequisites separately for ordinary
  team work and PM dispatch. Check the [Backlog columns](references/issues/backlog.md#setup)
  before PM dispatch. Check policy visibility and target drift against
  existing local refs, marking stale or unknown facts. Never fetch, install,
  claim, probe by launching, change hooks or write records.
- `$project stage` reports the current stage read-only. For
  `$project stage prototype`, `alpha` or `production`, follow [change stage](#change-stage).
- `$project setup` follows the procedure below. For unknown subcommands
  show help. Setup creates no assignments and never publishes.

## Change stage

On a direct user request only, validate the exact [stage](references/development.md)
and edit only the top-level `development` value in `.agents/project.yaml`.
Reject unknown values. Preserve comments and other settings. Do nothing
if already effective. Re-read with the project reader, check the diff and
report any stricter local rules or existing commitments. Never rewrite
approved checks, issue levels, retro settings or current assignments.
Reassess affected verification on adoption. Don't publish, dispatch, grant
authority or clear holds as part of this command.

## Setup

1. Inspect existing team, specification and PM instructions, setup hooks, tracking
   rules, remotes, base, delivery tools, CI, map and real entry points.
   Check for active owners, claims and incomplete deliveries. Preserve their
   inputs and reconcile before retiring any workflow. Protect hand edits.
   Confirm that destination paths and symlinks stay inside this repository.
2. Reuse saved decisions. Ask what [development stage](references/development.md)
   fits the project. Recommend `prototype` for new projects. Record it
   explicitly and tailor the example, verification and review defaults
   accordingly. Preserve stricter commitments on migration.
   On first setup offer ordinary work (`none`) or
   [Backlog.md](references/issues/backlog.md). Explain that with Backlog,
   the user's approval of a feature plan records the specification and tasks.
   Confirm permission for isolated worktrees. Offer any missing [VISION.md](references/vision.md#setup)
   and [ROADMAP.md](references/roadmap.md#setup) together. Let users
   choose either, both or neither. Preserve existing documents.
   In the same exchange ask **What should ship do in this project?** Offer
   [current branch, open PR, direct merge, custom or disabled](references/shipping/ship.md).
   Name detected destinations and confirm the actual choice, target, stopping
   point, verification and cleanup. For PM assignments, review [issue approval
   levels](references/approvals.md), including shipment. Confirm delegation through L4.
   Flag missing decisions for user review rather than assigning defaults.
   Record the agreement in project guidance.
   Preserve the project's
   [post-ship retro policy](references/retro.md#after-shipping).
   Offer automatic reports for all team tasks or substantial ones. Keep
   reports manual by default. Never infer publication authority from
   discovery. Resolve conflicts with project rules before saving.
3. Trace a real change from input through output and tests. Use it to
   [set up the team](#team-guidance-and-briefs). Record roles, limits and
   available model preferences in [project.yaml](references/project.md)
   without inventing IDs.
4. Preserve the established product guide. For a new baseline, propose
   `docs/product/README.md` as the index of implemented behaviour. Record
   `spec.guide` only once the file exists. Keep proposed features separate.
   For Backlog projects follow backend setup, retain the approved baseline
   or schedule `$pm baseline` separately. Keep the existing board,
   status order, IDs and history. Configure new boards only on request.
5. Migrate old rosters, policies and hand-written briefs. Update discovery,
   instructions, tests, links, tracking rules and hook references together.
   Route feature planning to `$pm spec`, baseline work to `$pm baseline`
   and standalone technical planning to `$team breakdown`. Preserve the
   approved revisions and move the project settings into the current schema.
   Keep setup markers and skip conditions. Retire only superseded copies
   owned by this workflow after verifying parity. Preserve unrelated skills.
   Keep shared procedures in the project skill.
6. Run `check`, review links, tracked and new paths, routing and the diff.
   Walk through a small change, shared writer conflict, failed QA check,
   interrupted run, explicit ship and unchanged retry without executing
   them. Verify repeat setup preserves the result. Report commands, decisions and gaps.

## Team guidance and briefs

Write the project's division of work into `.agents/team/guidance.md` and
the matching `.agents/team/briefs/<role>.md` files. For migrations, keep
hand-written instructions and agreed exceptions. Ask before changing a
conflicting responsibility. Reuse existing sections and role names.

- **Guidance:** Follow the [team modes](../team/SKILL.md#choose-the-mode).
  Keep Solo work local. For Focused and Full tasks, the Lead coordinates
  specialists, decides shared interfaces and checks the combined candidate.
  The PM schedules tracked issues, owns the board through Done and integrates
  and publishes assigned work. Name required Lead checks, human decisions
  and escalation boundaries before the [verification section](references/project.md#reviewed-inputs).
- **Implementation briefs:** Name the component, shared contracts, test
  commands and evidence each specialist owns. Keep diagnosis, fixes and
  regression tests with that owner. The Lead grants write access per task.
- **Peer communication:** In guidance and briefs, default to
  [direct coordination](../team/SKILL.md#direct-coordination) for technical
  questions. Name related roles, not session IDs. Route unavailable peers,
  disputed contracts and blockers to the Lead.
- **Review briefs:** Where independent QA is required, assign it visual
  comparisons and regression checks. Keep technical review independent and read-only. Reviewers
  record findings independently, alert the Lead and share reproductions
  with active owners unless the review is blind. They never fix defects.
  For visual projects, specify how to reproduce a reported issue and
  present [matched comparisons](../team/SKILL.md#visual-fixes) in the
  guidance and QA brief. For motion, include the verified normal-speed
  loop for inline presentation and the full-resolution source clip.
- **Handoffs:** Specify where each role stores detailed evidence. Request
  [short summaries](../team/SKILL.md#specialist-handoffs) with candidate,
  results, evidence paths and blockers. Name one place for the Lead's
  checkpoint so work can resume without rereading full reports.

Include a scheduling example in guidance using the traced change. Show
which owners can work in parallel and who writes each shared file. Trace a
blocking QA finding back to the component owner for a fix, then to independent QA
for a recheck. Show when the Lead must inspect conflicting evidence directly.
