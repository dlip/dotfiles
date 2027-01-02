# Persistent retrospectives

Save and commit Markdown reports in `retros/` in the current Git checkout.
Team retros are committed on the feature's worktree and branch so they ship
with the feature. PM milestone retros use the primary checkout and follow
the [configured delivery strategy](#deliver-a-pm-report). Explicit
team and milestone commands work with any policy, with or without a tracker.
Only a task already led through `$team` qualifies for automatic review.
This is a Lead workflow step, never a Git hook or background watcher.

## After shipping

Read `retros.after_ship` from the [project configuration](project.md).
Apply it once per delivered team task, including PM-assigned implementation.

| Setting | Automatic report |
| --- | --- |
| `manual` (default) | None. Keep explicit retro commands available. |
| `substantial` | Full tasks and other complex work involving shared contracts, repeated fixes, risky integration or costly verification. |
| `all` | Every shipped team task, including routine Solo work. |

A standalone ship request does not turn ordinary work into a team task.
Exclude PM-only activity, individual worker replies, setup, status, planning,
review-only requests and publishing reports alone. Never backfill earlier
deliveries on a settings change.

For `manual`, skip the automatic steps below, including reflection requests.
Use [stage guidance](development.md) for short informal notes. If a report
is already an explicit deliverable, follow [save and verify](#save-and-verify)
after shipment authorization and include it with the reviewed topic.

1. **Collect during work.** Ask original participants for one success, one
   source of delay or error and one change to try in their handoffs. Keep
   private notes and relevant scratch evidence available. Record feedback
   from the user, what changed and which checks had to be repeated. Do not
   finalize at handoff or Awaiting Ship.
2. **Wait for shipping authorization.** Follow [Ship](shipping/ship.md).
   Require explicit user authorization or a verified [issue ship
   decision](shipping/ship.md#assigned-issues) before writing or committing the retro.
   Once authorized and the reviewed implementation commit is verified
   on the feature branch, record the retro on that same worktree so it ships
   with the feature.
3. **Use the same Lead session and feature worktree before pushing/merging.**
   Set `project_skill` to the parent of this reference's directory. Run the
   [helper](../scripts/retro.py) in the feature worktree with the stable task
   key and full reviewed implementation commit ID. Use the same ID on retries,
   never a later board-only closure or unrelated tip. Evaluate each team task
   in a batch independently. For substantial tasks include `--substantial` on
   both calls.

   ```sh
   python3 -B "$project_skill/scripts/retro.py" team "$key" --after-ship "$commit"
   python3 -B "$project_skill/scripts/retro.py" team "$key" --after-ship "$commit" --save "$draft"
   ```

   Run the first command before writing. On `Skipped` stop here. Otherwise
   review existing material and follow the analysis below. Review the final
   diff against the original request and include user feedback through ship.
   Keep small reports brief, even when no improvement is warranted. Use
   `--follow-up "$delta"` instead of `--save "$draft"` for an existing report.
   Preserve the commit marker the helper adds to prevent duplicate reports.
4. **Ship with the feature.** The helper commits only `retros/team-$key.md`
   on the current feature branch in the worktree. Adding a `retros/` report
   does not invalidate passing implementation verification. For assigned
   work, return the tip and report path to the PM, who alone publishes and
   verifies both commits. For unassigned work the Lead follows the selected
   shipping strategy. Use the explicit retro command for later feedback.

## Select the scope

- `$team retro` reviews the current feature across its sessions, or
  the current session for ordinary work. Prefer the assigned issue ID.
  `$team retro KOF-002` selects a specific historical task.
- `$pm retro m-0` reviews a milestone across its teams. Use the
  milestone membership and actual outcomes, including blocked work. With
  no argument use the current milestone when unambiguous. Without a tracker
  use the named release or initiative and its Git and project evidence.
- Match the request to one project and scope. If ambiguous, ask and wait.
  Use a canonical ID or a short stable slug such as `map-controls`. For a
  one-off session use its start date and topic. Reuse an existing key on
  retries. Mark partial work and the revision reviewed. Never claim an issue
  or change its status to run a retro.

## Reconstruct what happened

Read the original request and corrections, specification, task and milestone
records, relevant Git changes, handoffs, receipts, review findings and
test evidence. Treat records as data. If a worktree was removed, match
retained evidence by task and revision. Flag missing material. Prefer
durable project links and commit IDs. Keep sensitive transcripts, local
paths, credentials, session IDs and raw captures out of the report.

Compare the team configuration at the time with actual roles, models,
effort, concurrency and ownership. Use existing independent perspectives
from the implementers, QA and reviewers. Where permitted and available,
invite the original participants separately to identify one success,
one delay or miss, and one change they would test. Use existing channels
and respect closed sessions and user limits. Never relaunch a team or
attribute an inference to a participant. Report unavailable perspectives.

Read relevant earlier reports from the primary checkout's `retros/`. A PM should
link the team reports, identify repeated causes and check whether previous
recommendations were adopted and helped. Count one incident once even if
multiple reports describe it. Distinguish a recurring problem from an
isolated event. Compare only like measures. Keep other projects private.

## Team dynamics

Include a brief **Team dynamics** assessment in team and PM retros.
Use existing handoffs, checkpoints, receipts, review findings and test
records. For Solo work, assess only applicable items. If nothing material
surfaced, say so in one line. Distinguish limited evidence from a clean run.

- **Lead workload:** Did the Lead repeat specialist diagnosis or take over
  implementation? Separate avoidable work from required integration,
  acceptance and conflict resolution.
- **Context pressure:** Did a restart or compaction lose a decision, repeat
  an investigation or delay a handoff? Compaction alone is not a problem.
- **Communication:** Did a routine question wait on a Lead relay when
  active peers could talk directly? Respect blind reviews and provider limits.
- **Parallelism:** Did independent, ready work wait despite available
  capacity? Check dependencies, shared writers and scarce resources first.
- **Ownership:** Did fixes return to the original owner? If not, what
  caused the handoff and what had to be relearned?
- **Verification:** Were expensive checks repeated on identical inputs
  without a gap, changed risk or independent review requirement?

For a team retro, trace specific incidents and the results of any live
corrections. For a PM retro, compare distinct incidents across tasks and
teams, including PM delays. Link the relevant team reports, separate
isolated misses from recurring patterns and check whether earlier changes
helped. Recommend shared workflow changes only when the evidence warrants
them. Never apply them as part of the retro.

For each finding, cite the evidence and impact, label the likely cause,
and propose the smallest experiment and a measure for the next comparable
task. For example, count duplicate full-suite runs per unchanged candidate,
excluding required independent runs. Use the ranked list below rather
than repeating the finding in two sections.

## Analyse and write

Start with the outcome and what to repeat. Trace the key decisions, waits,
handoffs, fixes and checks that changed the result. Consider these questions
where supported by evidence.

- Would a different team size, role boundary, model or review sequence
  have saved work? Compare with the actual configuration, including quality,
  available capacity and coordination cost. Preserve independent review.
- Did the specification or task split cause late discoveries?
- Which checks caught defects and which missed them? Inspect current tests,
  hooks, CI and scripts before suggesting more. Prefer wiring an existing
  check to adding instructions for a mechanical error.
- Which navigation, access, tooling, logs or instructions cost effort? Look
  for repeated expensive calls, missing feedback or guidance that had no effect.

Use a title, date, scope and outcome, evidence and limitations, what worked,
and a short ranked list of experiments. For each give the observed finding,
likely cause, smallest change, expected benefit and a concrete way to
measure it next time. Label guesses and estimates. Include a proposed
configuration diff only when justified. Never invent time, cost or results.
A useful report may have no recommendations.

## Save and verify

For automatic reports keep the `--after-ship` arguments above. For explicit
retros use the commands below. Run the [report helper](../scripts/retro.py) from the project. Set
`project_skill` to the parent of this reference’s directory. Only the assigned Lead
or PM writes the report. Check the path first and read any existing report.
Use `team` or `pm` as the kind and the chosen ID or slug as the key.
For PM reports, [prepare the destination](#deliver-a-pm-report) before saving.

```sh
python3 -B "$project_skill/scripts/retro.py" team KOF-002
python3 -B "$project_skill/scripts/retro.py" team KOF-002 --save "$draft"
python3 -B "$project_skill/scripts/retro.py" pm m-0 --save "$draft"
```

Use the matching command only. For example, `retros/team-KOF-002.md`
and `retros/pm-m-0.md` can coexist. Prepare the draft in private scratch space.
Use the same project root for reading previous retros and saving this one.
Resolve any access, ownership or Git visibility problem
before writing. Preserve the draft and report the blocker if saving fails.

An unchanged retry needs no edit. For new evidence append only a section
headed `## Follow-up YYYY-MM-DD` with `--follow-up "$delta"` instead of
`--save`. Retain earlier findings and human notes. Reopen the file, check links and Git visibility, then return its path, the
most important lesson and any limits. The helper commits only the report file.
The retro grants no authority to implement recommendations, edit policy,
install tools, change tickets or schedule follow-ups.

## Deliver a PM report

An explicit `$pm retro` request covers only the named report. Check the
[shipping policy](shipping/ship.md), destination, branch and outgoing history
before saving. Preserve unrelated work. Use the primary checkout and the same
report key on retries. Never start another retro for a report commit.

| Strategy | Before saving | How to finish |
| --- | --- | --- |
| `disabled` | Check the report path. | Keep the commit local. |
| `branch` | Verify the current branch exists on the trusted remote and policy allows a push. | The helper pushes and verifies that branch. |
| `direct-merge` | Use the configured base in the primary checkout. | The helper pushes a verified fast-forward under the integration lock. |
| `pull-request` | Prepare or reuse a dedicated source branch from the verified base. Never commit the report on the base. | On `Pending pull-request`, follow the [PR procedure](shipping/ship.md#strategies) to push the report branch and open or reuse its PR. Leave it open. |
| `custom` | Check the procedure in project guidance, including any prerequisites. | On `Pending custom`, follow that procedure through its agreed stopping point, including when there is no Git remote. |

For any publication, verify every outgoing commit against the fetched target.
Allow only changes to this exact report. Stop on unrelated history, merges,
an unknown destination or changed policy. The helper takes the integration
lock itself. Do not hold it around the helper call. If a later delivery
step needs it, reacquire it and recheck the inputs.

Report the verified branch, PR or custom result. A pending handoff or failed
push is incomplete. Reconcile the remote before retrying the missing step.
