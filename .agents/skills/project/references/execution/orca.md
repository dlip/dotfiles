# Orca coordination

Use Orca for supervised work in this checkout. Keep setup and status
free of worker launches. Before the first dispatch, load
`orca skills get orchestration` once per session. Follow the
installed guide for placement, messaging, wake-ups and recovery. If the
guide is unavailable, report that limitation before dispatch.

- Respect project routing and the active Lead. Check selected
  providers with `orca agent installed --environment local` and their
  model IDs with `orca agent models --agent <agent> --environment local`.
  Confirm supported efforts before assigning them. Listings do not prove
  login or quota. Keep existing fallback rules and avoid silent substitutions.
- Start ready workers with their actual assignments. For concurrent
  starts use `orca skills get orchestration --reference parallel-start`.
  Use a separate temporary spec file, receipt and error log per worker.
  Treat the request as data. Use the Lead's workspace for specialists on
  independent paths and for read-only reviews. Specify permitted operations in every brief.
- Record Run, Task and Dispatch IDs, workspace, target and ownership.
  Follow each receipt's `next`. End the turn for a wake-up when directed.
  Never poll. Resume the same owner with `orchestration send` for a related
  fix within the same scope. Use fresh workers for independent reviews.
- On failure or uncertain status use
  `orca skills get orchestration --reference recovery-and-cleanup`.
  Preserve partial work and verify ownership and termination before a
  retry or reassignment. Never infer exit from silence or elapsed time.

## Direct specialist messages

For [peer questions](../../../team/SKILL.md#direct-coordination), the Lead
shares the relevant live Dispatch IDs from start receipts in the brief or
a private assignment roster. Refresh contacts after retries and handoffs.
Confirm the peer belongs to the same active assignment and Run. Do not
guess from a role name or workspace. Use a targeted question, not a group
broadcast or a follow-up that might restart a finished worker:

```sh
orca orchestration send --environment local --type question \
  --to "dispatch:$peer_dispatch_id" --subject 'Fixture clarification' \
  --body-file "$question" --json
```

Check the receipt. Answer via `orca orchestration reply --environment local
--id <message_id> --body-file <answer_file> --json`. If blocked, end the
turn for the reply. Use `ask` for the coordinator, not peers. If routing
is refused or uncertain, preserve the receipt and escalate to the Lead
without resending. Only the Lead resumes a settled specialist.

## Update the PM during implementation

The PM supplies the issue ID and the ID of the Run that dispatched the Lead.
When the plan is ready, an approval is needed or decided, a criterion changes or [review starts, fails or passes](../issues/backlog.md#reconcile-progress),
the Lead hands off the **board update only** to the PM. Default status
messages and progress notes do not wake the PM. Use the original assignment's
Run ID even when the Lead coordinates a nested Run.

```sh
orca orchestration send --environment local --type handoff \
  --to "run:$pm_run_id" --subject "Update $id on the primary board" \
  --body-file "$update" --json
```

Include the assignment ID and plan, review phase or criterion index, result, candidate
revision and evidence path. Include decision keys, levels and recommendations
for approvals. Keep implementation with the Lead. Check the
receipt for the intended recipient and delivery. Continue unrelated work
without waiting, but do not cross an open approval gate. If delivery is uncertain, retain the update, follow
the receipt's recovery instructions and flag it for reconciliation. Never
poll or use `worker_done` for progress. The PM checks the active owner and
revision before [updating the board](../issues/backlog.md#reconcile-progress).

After final review the Lead sends the recommendation, exact topic and
implementation tip. If no retro is required, include the skip reason and
confirm all writers have stopped. Yield to the PM. If a retro
is due, the PM requests local preparation only after authorization, via
`orchestration send --environment local --type handoff` to the original
`dispatch:<id>`. The Lead returns the frozen final tip and retro outcome
to the PM's Run and stops writing. The [PM publishes](../shipping/ship.md#assigned-issues)
and reports the result to the Lead before release. Do not use `worker_done`
for an intermediate handoff. Pausing new dispatch does not block messages,
rechecks or specialist work for an existing assignment.

## Start a Lead

If team.lead specifies a route, verify the active Orca Lead against the
configured provider, model and effort. Check the actual chat settings. Never claim a
switch in place. On unknown or mismatch ask the user to confirm or select
the intended chat. Ask before substituting any unsupported settings or
retrying with another provider after a quota error. Never use a stale
project-specific Git setting to choose the Lead.

The PM stays in its own session. Verify the Lead route and nested delegation before claiming.
Use a separate spec, logs and receipt for each issue. Choose agent, model
and effort from team.lead and remote and base from the trusted target.
Omit optional routing flags when unset. For a new implementation assignment use

```sh
orca orchestration worker-start --environment local \
  --task-title "Implement $id" --spec-file "$spec" \
  --agent "$agent" --model "$model" --effort "$effort" \
  --worktree new-child --name "$id" --setup skip \
  --base-branch "refs/remotes/$remote/$base" --json
```

Record the actual branch and worktree from the receipt. Check initial
HEAD against the pinned commit before any edits. Respect the configured
worktree policy. Specialists normally use `--worktree current` with
their selected routes. Use a distinct workspace only with permission
and a defined integration path. Read-only reviews must explicitly
forbid edits. Reconcile a failed start before issuing a retry with
`--task` and `--retry-of` according to the guide. Replies and fixes use
the original dispatch. Follow receipt instructions and never poll.

## Release after PM checks

Orca can keep a worker open by default in a new worktree. The launch
receipt can say `keptOpen: true`, and `orca orchestration worker-show
--dispatch <id> --full --json` can later report
`terminalResource.retainedReason: "user_requested"` for that session.
Check the original launch arguments, receipt and any later Keep Open
request before attributing retention to the user. If the worker was kept
open by default and the cleanup checks pass, use
`orca orchestration worker-release --environment local --dispatch <id> --json`.
Follow the release receipt. Preserve a session explicitly kept by the user
or one whose identity or use is still uncertain.

From outside the confirmed dedicated child, follow the configured archive
policy and use `orca worktree rm --environment local --worktree <exact-selector> --json`.
Check the receipt and verify removal. Never force cleanup.
