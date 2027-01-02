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
| `$pm spec <feature>` | Draft the requirements and request a technical breakdown for approval. |
| `$pm baseline` | Document the existing product for separate review. |

The vision, roadmap and status reviews are read-only. Planning works with
or without a tracker. Only `$pm run` starts implementation through the PM.

## Specify a feature

> $pm spec Let users export filtered search results as CSV. Keep the current
> sort order and include results from every page.

The PM checks existing behaviour, overlapping work and release priorities.
Expect questions about cases like an empty search. Should the export contain
just the header, or should the download be unavailable?

The PM automatically asks a separate Lead for [`$team breakdown`](../team/README.md#break-down-a-specification).
You review two things together before implementation begins.

| Owner | Output | Example |
| --- | --- | --- |
| PM | [Product specification](../project/references/spec.md#specification-format) | Export every matching row in the displayed order, even across pages. |
| Lead | Technical breakdown | Share the filter and sort rules, then add export and test a result spanning two pages. |

You [approve the whole proposal](../project/references/project.md#specification-approval).
With Backlog.md, the PM records the specification and creates or updates
the agreed tasks. Approval can publish these planning files. The task owner writes the implementation plan when
work starts. Without a tracker, hand the chosen task to `$team implement`.

## Baseline an existing product

`$pm baseline` documents current behaviour. The team traces real user
journeys and checks the [product guide](../project/references/spec.md#product-guide)
against the software. A fresh agent reconstructs a representative slice
using the guide and declared inputs. You review the baseline separately.
Production code stays unchanged and no feature tasks are created.

## Approval levels

Review the [required level](../project/references/approvals.md) of each
issue decision in the breakdown, including shipping.
The Lead handles L1. The PM normally handles up to L2 and brings L3
(human preferred) and L4 (human required) to you.

- `$pm boost 4h` or `$pm boost 3 4h`: let the PM judge L3 decisions for four hours.
- `$pm boost 4 8h` or `$pm boost 4 until tomorrow 8am`: YOLO. Automatically accept verified
  positive recommendations through L4. “YOLO until tomorrow 8am” works too.
- `$pm reset`: return to L2 early.
- `$pm status`: see authority, expiry, pending decisions and recent approvals.

Only you can grant a boost. It applies to active and new
PM assignments here and survives restarts. It expires without a config edit.
Failed required checks, missing required proof and holds still block delivery. A boost never
starts a run or approves a new specification.

## Run approved work

The PM uses the [development stage](../project/references/development.md)
when planning and reviewing work. In prototype, expect a small experiment
you can try and a short account of what still breaks. Only blockers require
another review. Approved tasks keep their explicit requirements.

Use **`$pm pause`** to finish current tasks without starting another.
Existing teams can still run checks, fix issues and deliver. You can still
plan and approve new tasks. Pausing survives restarts and does not change
approval levels. Send **`$pm run`** to allow new assignments again. The PM
still checks separate holds, owners and dependencies before each claim.

1. Run [`$project check`](../project/README.md) to check dispatch prerequisites.
   The PM needs Backlog.md and approved inputs on the trusted target branch.
2. Send `$pm run`. The PM checks outstanding assignments, then selects
   approved, unassigned issues whose prerequisites have been delivered.
   Among eligible issues, the PM prefers **Now**, **Next**, then **Later**
   and uses backlog priority within each group.
3. Each issue gets a separate [Team Lead](../team/README.md) and worktree.
   The PM records progress and verified acceptance criteria on the primary board.
4. The Lead prepares the reviewed topic and any required retro. The PM
   resolves the [ship decision](../project/references/shipping/ship.md#assigned-issues),
   publishes and closes the task. Dependents wait for verified delivery
   and **Done** on the target.

**Draft → Approved → In Progress → In Review → Done**

Use **Awaiting Ship** only when waiting for shipment authorization.

Review findings or requested fixes return the issue to **In Progress**
with the same owner. The revised candidate goes through review again.
Ready and Blocked are derived from dependencies, decisions and eligibility.
The [Backlog procedure](../project/references/issues/backlog.md#reconcile-progress)
defines the evidence required at each transition.

For motion fixes and trials, the PM shows a [looping before-and-after comparison](../team/SKILL.md#inline-motion-comparisons)
in chat before asking for your decision. Full-resolution clips follow
for closer inspection.

During `$pm run`, the PM flags [coordination problems](SKILL.md#live-coordination)
as evidence arrives and works through the assigned Lead to resolve them.
Use `$pm status` for a local snapshot. Send `$pm run` again to resume an idle
run or pick up newly eligible work. There is no background watcher.

## Review a milestone

`$pm retro [milestone]` reviews delivery across teams, including partial
milestones. It compares [team dynamics](../project/references/retro.md#team-dynamics)
across tasks, checks whether previous fixes helped and recommends changes
for recurring problems. It commits a [report](../project/references/retro.md) under
`retros/` in the primary checkout. [Delivery](../project/references/retro.md#deliver-a-pm-report)
follows project policy. Branch and direct-merge projects can push the report
automatically. For PR or custom projects, the PM completes the configured
procedure. Disabled shipping keeps the report local.
For an individual feature, use `$team retro`.
