# Plan and coordinate work

[All project skills](../README.md) · [Skill instructions](SKILL.md)

Use `$pm status` to see what's delivered, what's in progress and what needs
a decision. With a roadmap, the PM groups work by outcome. Without one, the
PM reports the available project and issue state directly.

## Planning commands

| Command | Purpose |
| --- | --- |
| `$pm vision` | Compare product direction with plans and evidence. |
| `$pm vision update` | Record agreed changes to product direction. |
| `$pm roadmap` | Review priorities against existing work. |
| `$pm roadmap update` | Record verified progress and agreed priority changes. |
| `$pm design <feature>` | Prepare a [feature proposal](../design/README.md) and task breakdown for approval. |
| `$pm baseline` | Document the existing product for separate review. |

The vision, roadmap and status reviews are read-only. Planning works with
or without a tracker. Only `$pm run` starts implementation through the PM.

## Run approved work

1. Run [`$project check`](../project/README.md) to check dispatch prerequisites.
   The PM needs Backlog.md and approved inputs on the trusted target branch.
2. Send `$pm run`. The PM checks outstanding assignments, then selects
   approved, unassigned issues whose prerequisites have been delivered.
   Among eligible issues, the PM prefers **Now**, **Next**, then **Later**
   and uses backlog priority within each group.
3. Each issue gets a separate [Team Lead](../team/README.md) and worktree.
   The PM records progress and verified acceptance criteria on the primary board.
4. Review each issue at **Awaiting Ship**. Request changes or authorize
   shipping for that issue. Dependents stay blocked until the implementation
   and **Done** record are verified on the target.

Use `$pm status` for a local snapshot. Send `$pm run` again to resume an idle
run or pick up newly eligible work. There is no background watcher.

## Review a milestone

`$pm retro [milestone]` reviews delivery across teams, including partial
milestones. It commits a [report](../project/references/retro.md) under
`retros/` in the primary checkout. [Delivery](../project/references/retro.md#deliver-a-pm-report)
follows project policy. Branch and direct-merge projects can push the report
automatically. For PR or custom projects, the PM completes the configured
procedure. Disabled shipping keeps the report local.
For an individual feature, use `$team retro`.
