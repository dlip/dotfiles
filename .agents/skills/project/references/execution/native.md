# Native harness

Use built-in agent tools, messages, completion events and recovery handles.
Check documented capabilities and permissions of the current session and
its children. If a child cannot spawn specialists, the PM stops before
claiming. Never combine the two roles or replace missing agents with shell
processes. Keep the effective limits within the harness budget including
the Lead. Keep review independent.

For each role use the configured route when selectable and permitted.
Otherwise use the available native agent and its defaults. Report actual
routing and unobservable settings. Keep one owner for related follow-ups.

For [direct coordination](../../../team/SKILL.md#direct-coordination), share
verified same-assignment peer handles only when the harness permits
worker-to-worker messaging. Otherwise route questions through the Lead.
Never use another worker's terminal or start a replacement to pass a message.

For PM implementation dispatch, verify that isolated workspaces can start at the recorded
target. Prefer harness worktrees. When permitted, a fallback is
`git worktree add -b "$topic" "$path" "$target"` with a fresh dedicated
topic and unused absolute path outside the primary checkout. Confirm
capacity, permissions and absence of collisions before claiming. After
claiming, record creation, bind a separate Lead to that path, and require
it and all its specialists to check the actual root and HEAD before edits.
Reject same-checkout-only tools. A worktree alone cannot redirect a worker.
Pass the exact skill entrypoint, assignment and parent return channel.
Keep live board writes in the primary checkout.

Record actual agent IDs and placement. Send follow-ups through the same
handle and wait through the harness. On a lost receipt preserve the claim.
On confirmed non-start follow the backend's release rules and account for
any created workspace. If state cannot be inspected, stop for reconciliation.

After PM cleanup checks release owned sessions and remove only the confirmed
dedicated workspace through its creating tool. For plain Git run
`git worktree remove "$path"` from outside, without force. Verify removal
against `git worktree list --porcelain` before branch cleanup.
