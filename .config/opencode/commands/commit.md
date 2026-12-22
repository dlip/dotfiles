---
description: Commit the current task without pushing
model: opencode/deepseek-v4.1-flash-free#low
subagent: true
---

Inspect Git status and staged and unstaged diffs. Commit only changes belonging to the current task, including relevant new files. Preserve unrelated work and staging. If scope is ambiguous, ask. Check the selected diff for whitespace errors and write a concise, descriptive commit message. Never push, amend, or bypass hooks. Report the commit hash and subject, or explain why nothing was committed.

Additional context: $ARGUMENTS
