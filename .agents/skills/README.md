# Project skills

Start a chat in the Git repository you want to work on. The examples use
Codex syntax. Send each command as a separate message.

| What you want to do | Skill | Try it |
| --- | --- | --- |
| Inspect or configure a repository | [`$project`](project/README.md) | `$project check` |
| Specify features, prioritize releases and assign work | [`$pm`](pm/README.md) | `$pm spec Export filtered results as CSV` |
| Break down, build, review or ship a change | [`$team`](team/README.md) | `$team Fix the missing header in CSV exports` |

## First time in a repository

Run `$project` to see the current setup. If configuration is missing, run
`$project setup` to choose the team, issue tracker and shipping policy.
Use `$project check` to see which workflows are available.
Start with [prototype](project/references/development.md) for fast experiments.
Use `$project stage alpha` or `$project stage production` as the project matures.

## Choose a workflow

**For a change you can describe now**, give `$team` the task and the result
you expect. Review the changes and test results, then request fixes or send
`ship` in the same team chat. This works without an issue tracker.

**For a feature that needs planning**, start with [`$pm spec`](pm/README.md#specify-a-feature).
The PM drafts the requirements and automatically requests a technical
breakdown from a Team Lead. You review the specification, tasks, dependencies
and acceptance checks together. Already have a specification? Use
[`$team breakdown <spec>`](team/README.md#break-down-a-specification) directly.

- **Without a tracker**, send `$team implement <task>` for the agreed work.
- **With Backlog.md**, your approval records the specification and tasks.
  Use `$pm status` to check readiness and `$pm run` to assign eligible issues.
  Use `$pm pause` to stop starting new tasks without interrupting active
  teams. The PM checks the agreed ship level and publishes assigned work.

**For a release**, use `$pm roadmap` to review priorities and `$pm spec` for
each feature. Run approved work in dependency order, then use `$pm retro`
to review the milestone. Use `$team retro` for one task.

## Approval and delivery

If shipping is configured, approving the plan can publish the agreed planning files.
Implementation starts with a team request or PM dispatch. For [PM assignments](project/references/shipping/ship.md#assigned-issues),
shipping is an issue decision. Other implementation work needs an explicit
ship request.

Use `$team review` for a read-only assessment at any point. On tracked
work, [independent review](pm/README.md#run-approved-work) happens automatically
before delivery. With [approval levels](pm/README.md#approval-levels), you can
temporarily delegate issue decisions to the PM. Evidence is still required.
