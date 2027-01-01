---
name: team
description: "Use $team to lead ordinary project work, implement a PM assignment, review changes, save a feature retro or ship explicitly authorized work."
---

# Lead a team

Read [project policy](../project/references/project.md) and the current project's
guidance. A specialist performs only its brief and returns evidence. A
separately dispatched Lead may delegate within the assigned checkout.

- `$team implement <id>` requires a PM assignment. Follow
  [delivery](../project/references/delivery.md) first.
- `$team retro [issue-id]` follows the [retrospective](../project/references/retro.md)
  procedure for a feature or session. Save the report and stop. Skip
  implementation scheduling and shipping.
- `status` summarizes known ownership, evidence, checks and blockers only.
- No arguments means check [execution](../project/references/execution/check.md)
  and Lead readiness, then stop. Report routing and missing capabilities.
  Start no workers. A setup prompt cannot authorize work or publication.
- `$team ship` or standalone `ship` in this team chat (case insensitive)
  follows [shipping](../project/references/shipping/ship.md).
- For a task led through `$team`, retain the task key, original request,
  selected mode and [retro policy](../project/references/retro.md#after-shipping)
  with the handoff. This includes Solo work and PM-assigned implementation.
  Calling only `ship` in an ordinary chat never creates a team assignment.
  Keep the session and scratch evidence through user feedback, delivery
  and any required retro. Do not generate a report at verification time.
- For other requests use the workflow below. For delegated work, select
  [execution tools](../project/references/execution/check.md), read the selected
  briefs and name the mode, reason and ready owners. Use `complex_effort`
  for novel simulation or shared contract work when configured. Give
  reviewers read-only scope and allow only assigned test outputs.

## Planning review

When the PM requests design input, work read-only as a separate Lead.
Use the [execution route](../project/references/execution/check.md) for review
in the current checkout. Consult relevant specialists on feasibility,
shared interfaces, risks and verification. Ask QA what would disprove
the outcome. Identify who reviewed each concern and flag gaps.

Return the smallest independently testable deliverables. For each, include
an observable acceptance check, direct prerequisites, shared writers or
resources, parallel opportunities and links to work already covering it.
Start with one representative slice when the approach is uncertain.
Report disputed scope and trade-offs to the PM. Leave approval, record
updates and scheduling with the PM. Never claim or implement during review.

## Choose the mode

Choose the lightest mode that covers the consequences. Reassess when scope
changes. For review-only requests, use only the requested expertise and
keep the work read-only.

| Mode | Use | Review |
| --- | --- | --- |
| Solo | Questions, routine docs, isolated low-risk work | Lead handles the work and applicable checks. |
| Focused | One bounded change with one technical owner | Owner verifies the change. Independent QA checks the affected outcome. |
| Full | Cross-component changes, shared contracts or high-impact work | Review new interfaces early, prove a representative slice before expansion and review the combined result. |

The Lead owns direction, interface decisions, integration and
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
   coordination cost. Use `execution.max_workers` per team including
   reviewers, subject to lower user or platform limits. Start one if
   only one is ready. Leave trivial work with the Lead.
3. Keep one writer per file, including shared registration, manifests and
   generated output. Sequence work needing an unsettled interface, a
   conflicting write or an exclusive resource. Use a sample contract to
   unblock consumers where possible. Give each worker private test outputs.
4. Brief each worker with the original goal, owned deliverable, allowed
   paths and commands, invariants, evidence and stop condition. Reuse
   the owner for related fixes. Use the resolved role settings from
   project.yaml and the selected provider's fallback rules. Report
   actual routing. Never delegate beyond the current assignment.
   When automatic retros are enabled, ask each specialist and reviewer
   to include a brief reflection in their normal handoff before release.
   Keep notes with the evidence through feedback, fixes and shipping.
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
own work and the Lead integrate it before independent QA. Resolve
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
whole task needs one QA pass. Missing required reviews block sign-off.
After a fix, run affected tests and fresh independent checks for the changed behaviour or finding. Carry forward
unaffected evidence with its original identity. Repeat full technical
review when architecture, shared contracts or wider impact change, or
when the impact is unclear. Report missing evidence explicitly.
