# Design a feature

[All project skills](../README.md) · [Skill instructions](SKILL.md)

`$design` is a shortcut for [PM planning](../pm/README.md). Use either
spelling in the same conversation to continue a proposal.

| Shortcut | Equivalent PM command |
| --- | --- |
| `$design <feature>` | `$pm design <feature>` |
| `$design baseline` | `$pm baseline` |

## Start with the outcome

> $design Let users export filtered search results as CSV. Keep the current
> sort order and include results from every page.

The PM checks existing behaviour, plans and overlapping work, then helps
resolve open questions. For example, should an empty search produce a file
with only column headers?

A separate Team Lead reviews feasibility and proposes testable deliverables.
You review the [design and breakdown](../project/references/design.md)
together, including dependencies, acceptance checks and any roadmap changes.
Answering a question about one detail leaves the proposal open for review.

## After approval

Set [`design.approver`](../project/references/project.md#design-approval)
through `$project setup` before approving a plan, even without a tracker.
The PM confirms who approved the scope and what will be published.
Depending on [project settings](../project/README.md),
the PM can create linked Backlog.md tasks and publish the approved planning
files. To start building, use `$pm run` for eligible tracked work or give
the agreed task directly to [`$team`](../team/README.md) without a tracker.

## Baseline an existing product

Use `$design baseline` to document what the software already does. The team
traces real user journeys, checks the specification against the product and
tests whether a fresh agent can reconstruct a representative slice from the
documentation. You review the baseline separately. This leaves production
code unchanged and creates no feature tasks.
