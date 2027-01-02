# Choose execution tools

For a new run use the [project reader](../../scripts/project.py) with `--check`.
It looks for the installed Orca orchestration guide and matches the current
local Orca workspace to the Git root. Confirm that this session actually has
access to the selected tools and the necessary permissions. Prefer
[Orca](orca.md) when usable, otherwise [native](native.md). Read only the
selected procedure. A CLI on PATH alone proves nothing. Never launch a worker
to test a capability.

For `$pm spec` the PM requests [`$team breakdown`](../../../team/SKILL.md#breakdown)
from a separate Lead. For breakdowns and standalone [reviews](../../../team/SKILL.md#review),
consult specialists read-only in the current checkout. Use the selected
provider's current-workspace tools without a claim or implementation worktree. Do not run
implementation preflight for roadmap review or status.

For PM implementation check **before any claim** that the current session can start
a distinct Lead, that the Lead can delegate to its own specialists, and that
fresh reviewers can run. Verify depth, free capacity, worktree permission,
a dedicated checkout at the recorded target and the ability to bind the Lead
and its workers to that checkout. Pass `--nested` and `--isolated` to the
reader only for independently confirmed capabilities. Missing or uncertain
support blocks the claim. No check result grants permission. Check the
trusted target, actual tasks, routing and approvals separately.

For direct team work, check the selected roles and limits. No PM or child
worktree is required. If unable to delegate, keep Solo work local and report
missing checks. Never represent self-review as independent.

Record the actual provider, agent/model/effort or unknown, host, owner,
workspace, branch, task ID, target, [input fingerprints](../project.md#reviewed-inputs), revisions
and receipt IDs with the run. On interruption reconcile the original
provider, workspaces, ownership, changes and pending deliveries first.
Never fail over a live or uncertain assignment. Respect cancellation.
Transfer only after confirmed termination, checking for partial work and
recording the handoff. Preserve the same task and permissions.
