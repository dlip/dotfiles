---
name: project
description: "Use $project to inspect a project, run setup to create or migrate its team and policies, or check the installation and dispatch prerequisites."
---

# Manage a project

Work from the target checkout. Resolve the nearest Git root, check its
manifest, instructions and working changes. A home dotfiles repository can
enclose other projects. Never fall back to its configuration for a nested
project. If the target is unclear, resolve ownership before writing.

- `$project` shows the [configuration](references/project.md),
  commands, team retro policy, vision, roadmap and any missing setup.
  Keep it read-only.
- `$project check` validates the configuration, briefs, issue backend,
  local tools and [execution capabilities](references/execution/check.md).
  Report actual limits and missing prerequisites separately for ordinary
  team work and PM dispatch. For Backlog projects report how [review](references/issues/backlog.md#setup)
  is represented on this board. Check policy visibility and target drift against
  existing local refs, marking stale or unknown facts. Never fetch, install,
  claim, probe by launching, change hooks or write records.
- `$project setup` follows the procedure below. For unknown subcommands
  show help. Setup creates no assignments and never publishes.

## Setup

1. Inspect existing team, specification and PM instructions, setup hooks, tracking
   rules, remotes, base, delivery tools, CI, map and real entry points.
   Check for active owners, claims and incomplete deliveries. Preserve their
   inputs and reconcile before retiring any workflow. Protect hand edits.
   Confirm that destination paths and symlinks stay inside this repository.
2. Reuse saved decisions. On first setup offer ordinary work (`none`) or
   [Backlog.md](references/issues/backlog.md). Explain that approval
   can create Git-tracked specifications and dependent issues. Agree on the
   approver, issue creation after approval and permission for isolated
   worktrees. Offer any missing [VISION.md](references/vision.md#setup)
   and [ROADMAP.md](references/roadmap.md#setup) together. Let users
   choose either, both or neither. Preserve existing documents.
   In the same exchange ask **What should ship do in this project?** Offer
   [current branch, open PR, direct merge, custom or disabled](references/shipping/ship.md).
   Name detected destinations and confirm the actual choice, target, stopping
   point, verification and cleanup. Default to explicit authorization. Only
   enable [auto-ship](references/shipping/ship.md#auto-ship) on explicit opt-in;
   offer standing verification or [issue approval levels](references/approvals.md).
   For levels, confirm the named approver, delegation through L4 and the
   mapping for legacy issues. Record the agreement in project guidance.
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
   `design.guide` only once the file exists. Keep proposed features separate.
   For Backlog projects follow backend setup, retain the approved baseline
   or schedule `$pm baseline` separately. Keep the existing board,
   status order, IDs and history. Configure new boards only on request.
5. Migrate old rosters, policies and hand-written briefs. Update discovery,
   instructions, tests, links, tracking rules and hook references together.
   Route feature planning to `$pm spec`, baseline work to `$pm baseline`
   and standalone technical planning to `$team breakdown`. Preserve the
   existing `design.*` configuration keys and approved revisions.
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
  specialists, decides shared interfaces, integrates and checks acceptance.
  The PM schedules tracked issues and owns live board updates. Name required
  Lead checks, human decisions and escalation boundaries.
- **Implementation briefs:** Name the component, shared contracts, test
  commands and evidence each specialist owns. Keep diagnosis, fixes and
  regression tests with that owner. The Lead grants write access per task.
- **Peer communication:** In guidance and briefs, default to
  [direct coordination](../team/SKILL.md#direct-coordination) for technical
  questions. Name related roles, not session IDs. Route unavailable peers,
  disputed contracts and blockers to the Lead.
- **Review briefs:** Assign visual comparisons and regression checks to
  independent QA. Keep technical review independent and read-only. Reviewers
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
QA finding back to the component owner for a fix, then to independent QA
for a recheck. Show when the Lead must inspect conflicting evidence directly.
