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
  [auto-ship](references/shipping/ship.md#auto-ship) for verified PM assignments.
- **Retrospectives.** Keep reports manual or enable automatic reports for
  substantial work or every team task.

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
