---
name: create-project-team
description: "Create or improve the project-local $team skill with technical owners, scheduling, shipping and an optional document-driven workflow with $design and $overseer. Use for team setup. Use $team to coordinate work."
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

At first setup offer the ordinary team or a document-driven team with
`$design` and an Orca `$overseer`. Bundle the choice with the shipping
question. Explain that publishing a design on `p0/*` through `p3/*`
authorizes implementation. Confirm who may publish there and whether
the project permits Orca worktrees. Respect a request that already
makes the choice. Never enable this for a checkout that bans worktrees.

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

For document-driven projects also record the trusted remote, target branch
and whether publishing a ready design authorizes automatic shipping through
verified merge. Offer this only with a compatible merge policy. Prefer
history-preserving merges so stacked designs and cleanup can use Git ancestry.
Without that explicit setup choice keep the normal ship trigger. Never infer
automatic integration from permission to publish a design. For enabled
projects specify how to serialize merges (use the project's merge queue
or a shared local lock around final integration on a single host).
Check whether remote URLs resolve consistently from child worktrees.
With relative paths use the trusted primary checkout for remote operations.

For new document-driven teams, include automatic branch cleanup in the
shipping policy presented during setup. After verified integration the
overseer retires the exact ready branch locally and remotely, along with
the managed feature worktree and its temporary branch. The baseline
shipping coordinator retires `wip/baseline` after verified integration.
Explain the option to keep branches. Honor explicit retention policies
and preserve existing choices on updates unless the user changes them.
An unmerged push, an open PR or a successful worker report alone never
triggers cleanup. Keep ordinary teams' shipping choices unchanged.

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
| [Git inspection](assets/document-driven/features.py) | `team/scripts/features.py` |

- Give both sibling skills project-specific descriptions. Link them to the
  team's single project policy, including the local Orca agent selection,
  setup, concurrency, branch protections, integration and cleanup rules.
  Check Git, Python 3.8+ and Orca availability. Keep generated links local.
  Preserve the two-team limit and use the project’s regular worker limit
  inside each team. Make the project's merge and cleanup authority explicit.
- In the team entrypoint route `$team implement <branch>` to `feature.md`
  before the ordinary worker rule. Only an explicitly assigned feature
  coordinator may run the team from a dispatch. Specialists stay scoped.
  Apply the feature shipping exception in the ship section only when selected.
- Connect verified shipping to [branch cleanup](assets/document-driven/overseer.md#retire-shipped-branches)
  as a separate step in the generated policy. Link to the generated local
  instructions and assign a cleanup owner even when the target is updated
  directly. Record the expected tip of each branch separately. If a ready
  ref stays at the design commit, use that ID for its lease and verify
  implementation ancestry separately. If the feature ref advances through
  delivery, use its verified delivered ID. Adapt the feature handoff and
  inspection example to the actual publication route.
- Tailor baseline investigation to real entry points, test commands and
  specialist briefs. Use existing documentation where possible. Report
  `$design baseline` as the separate onboarding step. The skills and reviewed
  baseline must reach the target branch before feature teams can use them.
  Setup itself never creates a worktree, publishes docs or starts workers.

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
PR status. For document-driven projects also walk through baseline review,
a pushed draft, promotion, stacked designs, duplicate starts, an interrupted
run and cleanup after a verified merge. Cover a local-only baseline,
ready refs at design and implementation tips, an already removed ref,
a retention request, a dirty checkout, a moved remote tip and a failed
worker. Verify a second setup preserves the workflow and local policy.
Report the generated invocation, ownership, chosen shipping policy and
anything unverified.
