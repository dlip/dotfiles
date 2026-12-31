---
name: create-project-team
description: "Create or improve the project-local $team skill with technical owners, scheduling, shipping and an optional Backlog.md workflow with $design and $overseer. Use for team setup. Use $team to coordinate work."
---

# Create project team

Build a skill the project can keep in version control and use from a fresh
checkout. This skill authors the team. Creating, inspecting or updating it
does not launch workers, install tools, enable new hooks or start a task.
Preserve existing hook behaviour when updating references during a rename.

## Find the project

1. Work from the user's current project or named target. Inspect the working
   directory, repository root, instructions, existing skills and working
   changes. A home dotfiles repository may enclose an unrelated project.
   Check manifests and workspace boundaries before choosing the root. Never
   use this skill's installation directory as the destination.
2. Use `.agents/skills/team/SKILL.md` under the project root. The skill
   name is always `team` and the command is `$team` in every project.
   Put the project identity in the description and responsibilities.
   Check that the destination and parent symlinks stay inside the project.
3. Look for existing team skills and references from setup scripts. Update
   the local team in place. When migrating a project-prefixed coordinator,
   rename it to `team` and update invocation examples, links, setup paths
   and tests together. Keep its roster schema, provider preferences,
   shipping policy, hand-edited briefs and setup markers. Never overwrite
   an unrelated `team` skill. If ownership is ambiguous, ask one focused
   question. Respect existing changes and local tracking rules.

## Choose the workflow

At first setup offer the ordinary team or Backlog.md with `$design` and
an Orca `$overseer`. Bundle the choice with the shipping question.
Explain that design approval creates Git-tracked documents and dependent
tasks. The overseer uses eligible task IDs on the trusted target.
Confirm who approves work and whether the project allows implementation
worktrees. Respect an existing choice and any ban on worktrees.

Record the choice in the local team entrypoint. Keep it on updates and
treat existing teams with no setting as ordinary unless asked to upgrade.
Check the same ownership, symlink and tracking rules for sibling skills
as for `team`. Preserve customizations. Never remove a project's existing
skills just because a workflow is disabled.

## Agree on shipping during setup

Inspect the project's existing shipping instructions, remotes, default
branch and PR or merge-request tooling using read-only checks. Treat
detected settings as suggestions. Do not assume `origin`, `main` or GitHub.

At first setup, ask the user **“What should `ship` do in this project?”**
Offer these choices in one question, naming the actual remote and base
when known. If a policy already exists, summarize it and offer to keep it.

- Commit the task changes and push only the current branch.
- Commit and push the branch, then open a PR against the base if no
  matching open PR exists. Leave it open for review.
- Commit and push the branch, then merge into the latest base and push
  the base directly.
- Use a custom sequence, including local-only or disabled shipping.

Wait for an explicit choice before finalizing the team. Continue read-only
project discovery while waiting. If the user already specified the policy
in the request, use it. Ask only about material gaps such as the target
remote or branch, whether to commit uncommitted work, draft vs ready PR,
or merge method when relevant. Resolve conflicts with existing instructions
before writing a competing rule. Never infer permission from silence.

Record the agreed steps, target, stopping point and verification in the
project skill, or link to the authoritative project rule if it already
captures the agreement. Keep one source of truth. Reuse the saved choice
on later updates and ordinary team launches unless the user wants to
change it or the project has changed in a way that invalidates it.

For Backlog projects record the trusted remote, target, board location
and who can authorize delivery. Keep any agreed automatic delivery policy
only when compatible with the selected procedure. Otherwise retain the
explicit ship trigger. Approval records scope and never implies shipping.
Specify how board changes reach the target, how to serialize integration
and how to record completion after delivery. Check remote URLs from child
worktrees. Resolve relative remotes through the trusted primary checkout.

Explain cleanup of dedicated implementation worktrees and their temporary
topics. Keep existing retention preferences. Only the overseer may clean
up a confirmed delivery. Preserve user work, shared branches, task history
and evidence. A push, an open PR or worker completion alone is insufficient.
Keep ordinary teams' shipping choices unchanged.

Setup configures future behaviour only. Never ship during setup.

## Derive responsibilities from the code

Read the repository map, relevant architecture notes, entry points, test
targets, CI and build scripts. Trace a real change from input to observable
outcome. Find the interfaces where independent work meets, including data
formats, generated inputs, shared state and compatibility obligations.

Choose specialists for durable technical responsibilities. Keep related
work together when it shares a contract or writer. For example, an importer
may need a data producer, a shared runtime owner and a feature integrator.
A service may need a storage owner, an API owner and a client owner. Use
only roles supported by this project. Avoid a specialist per feature,
character, language or directory. In a small project one owner can cover
several responsibilities. Keep QA and technical review independent.

## Write the local skill

- Write `SKILL.md` with YAML `name: team` and a project-specific `description`
  that distinguishes using the team from creating teams. Include the project goal,
  the local instruction and test entry points, a responsibility table and
  one real example showing what can overlap and what must wait.
- Read [the coordinator workflow](assets/workflow.md). Incorporate it into
  the local entrypoint, adapting terms to the project. Write a concrete
  `ship` section with only the selected procedure. Put the automatic
  retrospective inside that command, including when the command delegates
  to an existing project rule. Remove obsolete task-completion triggers
  when upgrading an older team. Preserve normal QA and technical reviews.
- Write a short `briefs/<role>.md` for each selected owner and reviewer.
  Give actual repo-relative paths, exclusive responsibilities, shared
  interfaces, checks, expected evidence and escalation boundaries. Keep
  assignment-specific write permissions with the coordinator. Use Markdown
  links relative to the file containing them.
- Keep one source of truth for routing. A compact table suffices unless
  the project uses a roster file. Identify the supported coordinator and
  delegation mechanism. For Orca projects adapt [the Orca notes](assets/orca.md)
  into the project skill. Otherwise use the project's supported mechanism
  and permission rules. Never assume a backend, model ID or quota. Include
  an honest fallback for environments without delegation.
- The generated skill must stand alone. Resolve all references locally.
  Leave out personal paths, credentials, session IDs and instructions
  specific to unrelated projects. Limit changes outside the skill to
  relevant discovery links, tracking rules and required project docs.

## Generate the optional skills

Skip this section for ordinary teams. For enabled projects copy these assets
into the project's `.agents/skills/` and adapt the Markdown in place.

| Source | Destination |
| --- | --- |
| [Authoring](assets/document-driven/design.md) | `design/SKILL.md` |
| [Supervision](assets/document-driven/overseer.md) | `overseer/SKILL.md` |
| [Feature delivery](assets/document-driven/feature.md) | `team/feature.md` |

- Check Git, the system `backlog` CLI and Orca. Inspect the existing board,
  including status order, task prefix, priorities, acceptance checks and
  project paths. Preserve existing settings and use the CLI for records.
  If board initialization is requested and none exists, use
  `backlog init "Project name" --defaults --check-branches false --include-remote false --no-agent-instructions`
  with the real name at the project root. Use the first status for approved
  work, the final one for verified delivery and drafts for review.
  For a new board configure Approved, In Progress, Awaiting Ship and Done,
  default Approved and priorities P0 through P3 in the project config.
  Keep auto-commit and cross-branch aggregation off for target-based
  dispatch. If an existing board aggregates branches, use an isolated
  target-only view or resolve that setting with the user before dispatch.
- Adapt the three assets to the actual CLI, statuses, target, approval,
  shipping and cleanup policies. Add the Backlog workflow to the local team
  entrypoint. Route `$team implement <task-id>` to `feature.md` before the
  ordinary worker rule. Only the assigned coordinator can delegate.
  Preserve project routing and a maximum of two simultaneous teams,
  subject to lower limits. Specialize the child launch and recovery
  commands to the installed Orca guide.
- Keep the established product guide distinct from proposed changes.
  Design approval creates or updates Backlog docs and tasks in the
  primary checkout. Use the native ready list and direct dependencies for
  scheduling. Keep task status in one place. Include task ID, target,
  approved task revision and linked document revisions in every assignment.
  Give the team a single route for status handoff, delivery and recovery.
- On migration retire obsolete design-ref discovery, promotion, scripts
  and examples only for the workflow being replaced. Reconcile existing
  tasks, approvals and active owners first. Preserve unrelated skills,
  Git refs and user changes. Never infer authorization from Git names.
- Tailor baseline investigation to actual entry points, test commands
  and specialist briefs. Keep `$design baseline` separate from feature
  approval. Require the reviewed baseline, board and local skills on the
  target before dispatch. Setup never launches workers or publishes data.

## Verify without dispatch

Validate the frontmatter, names, relative links, roster and brief coverage.
Keep angle brackets out of skill descriptions. Put command syntax in the
body. Run the installed skill validator on each generated skill if available.
Check quoted commands against real scripts or CI. Run the project's relevant
skill or configuration tests when available. Review the diff, including new
files, and check a second invocation would preserve the result.

Walk through a small change, a multi-owner change with a shared file,
an interruption, ordinary completion and an explicit `ship` request.
Dry-run the selected procedure in reasoning only. Check its stopping
point, an unchanged retry, and the retrospective with and without a
high-value finding. For PR workflows cover existing, absent and unknown
PR status. For Backlog projects test draft promotion, repeat approval,
priority order, blocked dependencies, stale claims, changed documents,
an interrupted start and verified completion. Use a disposable board for
mutations. Confirm a local Done cannot unlock work on the shared target.
Check ambiguous ownership, retained worktrees and cleanup retries. Report
the invocation, ownership, shipping policy and remaining gaps.
