# Break down, build, review and ship

[All project skills](../README.md) · [Skill instructions](SKILL.md)

## Break down a specification

> $team breakdown backlog/docs/export.md

Supply a proposal in chat, an existing file or a Backlog document ID.
The Lead identifies the affected components, interfaces and risks, then
returns testable tasks with dependencies, acceptance checks and opportunities
to work in parallel. This is read-only. [`$pm spec`](../pm/README.md#specify-a-feature)
requests the same breakdown automatically.

## Implement a task

Give the Lead a task and an observable result.

> $team Fix CSV exports so the header appears exactly once, even when the
> results span multiple pages. Add a regression test.

You can also use `$team implement Add the agreed CSV header test`. The owner
plans the files, tests, steps and verification. A tracked issue requires a
PM assignment. Use `$pm run` to dispatch approved work.

## Review a change

> $team review Check the CSV export diff for data loss and incorrect quoting.

Supply a target or run `$team review` on uncommitted changes. The Lead
reports findings with locations, impact and evidence, plus any missing checks.
The review leaves files and issue status unchanged.

## How the Lead chooses a team

| Mode | When it fits | Verification |
| --- | --- | --- |
| Solo | Routine documentation or isolated low-risk work | The Lead runs the applicable checks. |
| Focused | A bounded change with one technical owner | The owner verifies the change and independent QA checks the outcome. |
| Full | Shared interfaces, multiple components or high-impact work | The team proves a representative slice, then independently reviews and tests the integrated change. |

The Lead can parallelize independent work while keeping one writer per file.
Missing required reviews block sign-off. After a fix, the team repeats the
affected checks.

## Commands in a team chat

| Command | What happens |
| --- | --- |
| `$team` | Check readiness and available roles without starting workers. |
| `$team status` | Summarize owners, evidence, checks and blockers. |
| `$team breakdown <spec>` | Propose tasks and dependencies without creating issues. |
| `$team implement <task>` | Build a direct request or accept an existing [PM assignment](../pm/README.md). |
| `$team review [target]` | Assess changes without applying fixes. |
| `$team ship` or `ship` | Authorize delivery of the reviewed work under the project's shipping policy. |
| `$team retro [issue-id]` | Save and commit a retrospective for the feature or session. |

## What shipping means

Check [`$project`](../project/README.md) to see the configured destination.
The [shipping policy](../project/references/shipping/ship.md) can push the
current branch, open a PR, merge directly, run a custom procedure or disable
shipping. For [PM assignments](../project/references/delivery.md), an open
PR leaves the issue awaiting integration. **Done** requires verified delivery
and closure on the trusted target.

If [automatic retrospectives](../project/references/retro.md) are enabled,
the Lead commits the report on the feature branch after you authorize
shipping so it travels with the change.
