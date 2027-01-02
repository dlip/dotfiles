# Configure a project

[All project skills](../README.md) · [Skill instructions](SKILL.md)

Run these commands from the target checkout. Each Git repository owns its
configuration, even when it sits inside a larger dotfiles checkout.

| Command | What happens |
| --- | --- |
| `$project` | Show the team, policies, planning documents and missing setup. |
| `$project setup` | Create or migrate the configuration and check the result. |
| `$project check` | Check local tools, role briefs, tracker and execution capabilities. |

The first and last commands are read-only. Setup asks about missing
decisions, preserves existing choices and leaves implementation and
publication for later.

## Decisions during setup

- **Tracking.** Choose `none` for [direct team work](../team/README.md) or
  [Backlog.md](references/issues/backlog.md) for [PM dispatch](../pm/README.md).
  Decide who [approves feature plans](references/project.md#specification-approval)
  with either option. With Backlog.md, choose whether approval creates tasks.
- **Planning.** Add [VISION.md](references/vision.md) for product direction
  and [ROADMAP.md](references/roadmap.md) for release priorities. Both are optional.
- **Delivery.** Choose what [ship](references/shipping/ship.md) should do,
  where changes go, which checks must pass and whether to keep worktrees.
  Shipping is disabled by default. For direct merges, you can opt into
  [auto-ship](references/shipping/ship.md#auto-ship) for verified PM assignments
  or [approval levels](../pm/README.md#approval-levels) for individual decisions
  with temporary PM delegation.
- **Retrospectives.** Keep reports manual or enable automatic reports for
  substantial work or every team task.

## How setup divides the work

Setup uses a real change from your repository to write [team guidance and
role briefs](SKILL.md#team-guidance-and-briefs). Small Solo tasks stay
with the Lead. For Focused and Full tasks, the Lead coordinates specialists,
resolves shared design decisions and checks the integrated result. Component
owners diagnose and fix defects. Independent QA and technical reviewers
verify the work without taking over fixes.

Specialists ask each other technical questions directly when supported.
The Lead handles blockers, shared decisions and unavailable peers.
Each role reports the result, blockers and evidence paths in a short
handoff. The Lead keeps a checkpoint for resuming work. On existing
projects, setup preserves custom instructions and asks about conflicts.

## Where settings live

| File in the target repository | Purpose |
| --- | --- |
| [`.agents/project.yaml`](references/project.md) | Team roles, execution limits, tracker and delivery policies |
| `.agents/team/briefs/<role>.md` | Each specialist's responsibilities |
| `.agents/team/guidance.md` | Project checks, ownership and examples of how to divide work |

The [project reader](scripts/project.py) requires Python 3.10+, kislyuk's
`yq` and `jq`. If direct work is available but PM dispatch is blocked, see
the [execution requirements](references/execution/check.md). Dispatch also
needs a separate Lead who can delegate, permission to use isolated worktrees
and an approved [baseline](../pm/README.md#baseline-an-existing-product).

For a new project, `docs/product/README.md` can index implemented behaviour.
Approved feature specifications live in `backlog/docs/` and linked tasks in
`backlog/tasks/` when using Backlog.md. The team updates the product guide
as changes ship. Existing guide paths and `design.*` settings still work.
