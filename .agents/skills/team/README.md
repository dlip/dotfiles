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

The [development stage](../project/references/development.md) sets review
depth. In prototype, the Lead can try a reversible change directly and show
the result. Expect independent checks on high-risk changes and whenever
the agreed task or project requires them.

| Mode | When it fits | Verification |
| --- | --- | --- |
| Solo | Routine documentation or isolated low-risk work | The Lead runs the applicable checks. |
| Focused | A bounded change with one technical owner | The owner verifies the change. Independent QA checks the outcome when required. |
| Full | Complex shared interfaces, cross-system risks or high-impact work | The team proves a representative slice, then independently reviews and tests the integrated change. |

In Focused and Full work the Lead decides shared interfaces, integrates
changes and checks acceptance. Specialists diagnose and fix their own
components. Where required, QA independently checks regressions and visuals. Each
owner sends a [short handoff](SKILL.md#specialist-handoffs) with results
and paths to the detailed evidence.

[Specialists talk directly](SKILL.md#direct-coordination) by default.
For example, QA records a low blade strike, alerts the Lead and sends the
matched frames straight to the active animation owner. The Lead coordinates
the fix and a fresh independent comparison. If the owner is no longer
active, the Lead routes the finding. Required user approvals stay open
until granted.

## Reviewing a visual fix

Expect [before-and-after evidence](SKILL.md#visual-fixes) showing the
version you flagged beside the correction. For motion, the team shows
a [looping comparison](SKILL.md#inline-motion-comparisons) right in the
chat, then links the full-resolution clips. If the chat cannot play the
loop, you get matched frames and the synchronized clip instead.
For example, a ragdoll fix should show the same hit and landing with
the old and proposed joint settings. Comparing two renderers with the
same settings only tells you whether they agree.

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
and closure on the trusted target. Include the [ship level](../pm/README.md#approval-levels)
in the breakdown. The Lead prepares the reviewed topic and any required
retro. [Only the PM publishes](../project/references/shipping/ship.md#assigned-issues)
assigned work and closes the task.

Team retros include a [team dynamics check](../project/references/retro.md#team-dynamics).
For example, if the Lead repeated a specialist's investigation after a
context reset, the report identifies what was missing and how to test a
better handoff next time.

If [automatic retrospectives](../project/references/retro.md) are enabled,
the Lead commits the report on the feature branch once shipping is
authorized so it travels with the change.
