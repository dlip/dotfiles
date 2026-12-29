## Coordinate the task

With no task, report readiness and stop. A status request only summarizes
known work and blockers. Route a standalone `ship` request directly to
the coordinator's shipping procedure. A dispatched specialist performs its assignment
and reports back without starting a team. Keep the user's requested scope,
permissions and project rules in force.

Choose the lightest mode that covers the consequences. Reassess when scope
changes. For review-only requests, use only the requested expertise and
keep the work read-only.

| Mode | Use | Review |
| --- | --- | --- |
| Solo | Questions, routine docs, isolated low-risk work | Coordinator handles the work and applicable checks. |
| Focused | One bounded change with one technical owner | Owner verifies the change. Independent QA checks the affected outcome. |
| Full | Cross-component changes, shared contracts or high-impact work | Review new interfaces early, prove a representative slice before expansion and review the combined result. |

The coordinator owns direction, interface decisions, integration and
acceptance. Keep one continuing owner for each shared implementation.
Preserve the user's decision rights. A team assignment adds no permission
to publish, commit or perform external actions.

## Schedule automatically

Decide what can run together on every request, result, failure or change
of scope. No keyword is needed. Honour explicit sequencing and worker limits.

1. Identify the outcome, baseline, constraints, required proof and what
   would disprove success. For substantial work, keep a short record of
   deliverables, dependencies, owners, writable paths, resources and checks.
2. Start only assignments whose inputs are ready and whose outputs will be
   used. Run independent ones together when the saved time justifies the
   coordination cost. Default to at most three active workers including
   reviewers, subject to lower project or platform limits. Start one if
   only one is ready. Leave trivial work with the coordinator.
3. Keep one writer per file, including shared registration, manifests and
   generated output. Sequence work needing an unsettled interface, a
   conflicting write or an exclusive resource. Use a sample contract to
   unblock consumers where possible. Give each worker private test outputs.
4. Brief each worker with the original goal, owned deliverable, allowed
   paths and commands, invariants, evidence and stop condition. Reuse
   the owner for related fixes. Use medium effort for routine integration,
   regression checks and capture, high for novel shared logic, complex
   specialist work and technical review when the backend supports it.
5. Inspect results before releasing dependents. Start newly ready work
   without waiting for unrelated tasks. Keep a recoverable record of
   assignments, evidence, remaining checks and unresolved ownership.
   If interrupted, verify ownership and the actual state before resuming.
   If delegation is unavailable, do permitted work locally and identify
   any missing independent review.

## Verify and review

For new shared contracts, have the owner describe producers, consumers,
sample data, backwards compatibility and failure cases. Get an early
independent read-only technical review before dependent implementation.
Choose a small slice covering the distinct risks. Have owners check their
own work and the coordinator integrate it before independent QA. Resolve
blockers before expanding.

Use the same immutable candidate and baseline for all reviewers. Record
the source revision, changed and new files, build or artifact IDs, settings
and reproducible inputs. Keep mutable workspaces separate. Give QA the
user's outcome and constraints without the implementer's verdict. Compare
like conditions through the real entry point. Label staged tests and
distinguish new defects, inherited issues and subjective feedback.

Before sign-off, verify the combined result against the project checks.
For Full work, run fresh independent QA and read-only technical review of
the whole change together when ready. A single reviewed slice covering the
whole task needs one QA pass. After a fix, run affected tests and fresh
independent checks for the changed behaviour or finding. Carry forward
unaffected evidence with its original identity. Repeat full technical
review when architecture, shared contracts or wider impact change, or
when the impact is unclear. Report missing evidence explicitly.

## Ship

Only an explicit user request to ship invokes this procedure. Recognize
standalone `ship` case-insensitively. A discussion of shipping, setup,
status, ordinary completion or a worker report never triggers publication
or the automatic retrospective. Preserve the evidence needed for a later
ship request in the handoff.

1. Read the project's agreed shipping policy. Check the current branch,
   working tree, upstream and complete outgoing change. Stop on missing
   policy, ambiguous ownership or destination, conflicts, failed required
   checks or a prohibited action. Protect unrelated work and never force-push.
2. Reuse sufficient passing evidence for the exact change. Run only
   missing or invalidated checks, including any affected by a merge.
   Perform the retrospective below for substantial work before publishing.
3. Execute only the project's selected steps. Verify the resulting commit
   and branch or PR on the remote when applicable. Report the outcome,
   working tree, checks reused or run and any remaining blockers.

### Shipping procedure to specialize during setup

Keep just the chosen path and replace this guidance with the agreed
project-specific instructions. Commit only authorized task changes.

- **Branch only** — Push the current branch to the agreed remote and
  stop. If already on the protected base, clarify before pushing to it.
- **Pull request** — Push the source branch. Find an open PR or merge
  request matching the destination repository, base and exact source
  repository and branch. Reuse the matching PR and return its URL.
  Create one only after confirming absence. On failed or ambiguous lookup
  or uncertain creation, verify before retrying. Never merge under this policy.
- **Direct merge** — Fetch the latest base, push the source, merge by
  the selected method, verify the merged result, then push the base.
  Follow the agreed local branch synchronization and checkout rules.
  Respect branch protections. Never switch to another publishing route
  without authorization.
- **Custom or disabled** — Follow the recorded limits exactly. Leave
  disabled shipping free of Git mutations and external actions.

### Automatic self-review on a ship request

The coordinator reviews the work being shipped once it knows the scope.
Include Full work and any other large or complex effort, including Solo
work that grew through repeated fixes, risky integration or costly manual
steps. Review the whole outgoing change once, even across sessions.
Skip routine changes and avoid repeating the review on an unchanged retry.
Keep normal implementation checks and independent reviews on their usual
schedule.

Use the task record, actual diff and evidence. Check the outcome against
the original request, then look for repeated effort, late discoveries,
avoidable waiting, overlapping ownership, redundant reviews and checks
that missed a real failure. Handle actual defects under the project's
shipping rules. Always disclose unresolved defects, risks and verification gaps.

Surface at most two improvement suggestions, only when a concrete incident
or measurement points to a substantial recurring saving or prevents a
serious repeat failure. For each, give the evidence, underlying cause,
smallest useful change and a way to measure the benefit. Label estimates.
Include worthwhile suggestions in the ship result without delaying the
agreed procedure. If nothing clears that bar, omit the retrospective entirely.

This is a coordinator step. It needs no separate prompt, extra worker,
scheduled job or saved report. Suggestions do not authorize extra work.
Leave process changes, new tickets and edits to shared instructions for
the user to request.
