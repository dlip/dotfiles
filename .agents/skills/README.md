# Project skills

Start a chat in the Git repository you want to work on. The examples use
Codex syntax. Send each command as a separate message.

| What you want to do | Skill | Try it |
| --- | --- | --- |
| Inspect or configure a repository | [`$project`](project/README.md) | `$project check` |
| Plan releases, check progress or assign approved issues | [`$pm`](pm/README.md) | `$pm status` |
| Work out what a feature should do | [`$design`](design/README.md) | `$design Export filtered results as CSV` |
| Build, review or ship a change | [`$team`](team/README.md) | `$team Fix the missing header in CSV exports` |

## First time in a repository

Run `$project` to see the current setup. If configuration is missing, run
`$project setup` to choose the team, issue tracker and shipping policy.
Use `$project check` to see which workflows are available.

## Choose a workflow

**For a change you can describe now**, give `$team` the task and the result
you expect. Review the changes and test results, then request fixes or send
`ship` in the same team chat. This works without an issue tracker.

**For a feature that needs planning**, start with `$design`. The PM and a
Team Lead review the proposal and break it into testable pieces. You decide
whether to approve the scope, dependencies and acceptance checks.

- **Without a tracker**, give `$team` the agreed work when you're ready.
- **With Backlog.md**, use `$pm status` to check readiness and `$pm run` to
  assign eligible issues. Each Lead verifies their change and waits at
  **Awaiting Ship** for your decision.

**Plan approval and shipping code are separate decisions.** If shipping is
configured, approving the plan can publish the agreed planning files.
Implementation starts with a team request or PM dispatch. Shipping the
implementation requires your explicit request.

After delivery, use `$team retro` to review one task or `$pm retro` to look
for patterns across a milestone.
