---
description: Commit the current task and push the current branch
model: opencode/deepseek-v4.1-flash-free#low
subagent: true
---

Inspect the current repository, branch, upstream, status, and staged and unstaged diffs. Commit only changes belonging to the current task, including relevant new files. Preserve unrelated work and staging. If scope is ambiguous, ask. Check the selected diff for whitespace errors and write a concise, descriptive commit message. Skip committing if there are no changes.

Push the current branch to its matching upstream, or set its upstream to the same branch on origin if none exists. Stop on detached HEAD, a mismatched upstream, or a failed check or push. Never force-push, change branches, bypass hooks, or rewrite history. Report the commit hash and remote branch or the blocker.

Additional context: $ARGUMENTS
