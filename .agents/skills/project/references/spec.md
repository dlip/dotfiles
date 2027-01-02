# Product specifications

## Feature specification

`$pm spec <feature>` coordinates the proposal, engineering breakdown and
approval in one conversation. Accept a new idea or an existing specification.
Resume matching work at the first unresolved step, preserving prior decisions.

1. Read the [vision](vision.md#review) and [roadmap](roadmap.md#review)
   when present, relevant product guidance, existing behaviour and tests.
   Explain which intended outcome the feature serves and any trade-offs.
   Resolve conflicts with the user before assuming a new direction. Keep
   vision changes separate from feature approval.
   Check the configured backend for proposals,
   milestones, delivered work, active owners and dependencies. Identify
   overlaps, conflicts and what this feature would displace. Without a
   tracker use project notes and existing plans. Check relevant earlier
   [retrospectives](retro.md) for lessons the Lead can use. Distinguish
   experiments the user accepted from suggestions still awaiting review.
2. Apply the [development stage](development.md). In prototype name one
   decision this experiment informs, the shortest way to try it and what
   can safely break. Avoid future-proofing as an acceptance criterion.
   Work out the intended outcome, constraints, alternatives and unresolved
   decisions with the user. Use the [specification format](#specification-format)
   in chat or in a clearly marked draft.
   Preserve the current specification and active assignments.
3. **Before approval**, automatically request [`$team breakdown <spec>`](../../team/SKILL.md#breakdown)
   from a separate Lead using the [configured route](execution/check.md).
   Pass the stage, exact draft and revision, relevant vision principles, roadmap
   impact, existing work and open questions. Reuse a completed independent
   breakdown if its scope, inputs and evidence still match. Keep this step
   read-only. If review is unavailable, label any suggested
   split provisional, disclose missing input and wait for the user's direction.
4. Present the specification and the Lead's proposed breakdown together.
   Check that every acceptance criterion has a task and a verification
   method. Resolve tasks outside the proposed scope. Include the scope,
   preserved behaviour, feasibility, compatibility, uncertainties,
   milestone and priority changes, direct dependencies and acceptance checks.
   For Backlog tasks, include each [decision and approval level](approvals.md#plan-and-record)
   in the breakdown, including shipping. Explain what to reuse, revise or defer. Resolve review findings and repeat
   affected planning if the scope changes. Tell the user which files
   approval would publish and where. Request [explicit approval](project.md#specification-approval)
   of the complete proposal and wait for their answer.
5. Recheck the policy and reviewed proposal before acting on approval.
   Record the reviewed scope and any agreed [roadmap changes](roadmap.md#update).
   With Backlog.md, [record the specification and tasks](issues/backlog.md#backlog-after-specification-approval)
   in the same turn. Follow [ordinary planning](issues/none.md) without a tracker.
   Preserve IDs and revisions on repeat approval. When `shipping.strategy` is
   configured (not `disabled`), the user's plan approval authorizes
   shipping those recorded planning files (specification, tasks, milestone and
   agreed roadmap updates) together to the trusted target under the
   [integration lock](shipping/ship.md#integration-lock), committing only
   those files, preserving unrelated local edits and skipping any team retro.
   Stop before `$pm run` dispatch.

A plain-language approval of the whole proposal counts. A question or
choice about one detail does not. Keep unapproved work in chat or explicit
drafts. On later scope changes pause affected work and reconcile all
consumers before resuming against the revised approval.

## Specification format

Use the same structure for proposals in chat, Backlog documents and agreed
project files. Keep the detail proportional to the feature.

- **Problem and outcome.** Who needs this, why, and what changes for them?
- **User stories.** Describe the main journey and relevant alternatives.
- **Requirements.** State observable behaviour, business rules, defaults,
  edge cases, failure handling and behaviour to preserve.
- **Constraints and exclusions.** Record compatibility, operational limits,
  explicit non-goals and unresolved decisions.
- **Acceptance criteria.** Give each check a stable label, initial conditions,
  action and observable result. Include failure cases where they matter.

Keep the Lead's technical breakdown alongside the specification for approval.
On a tracked project it becomes linked tasks. Keep file-by-file plans, test
commands and progress with the [task owner](../../team/SKILL.md#implementation).

## Product guide

Use the established guide as a map of implemented behaviour. For a new
guide, start with `docs/product/README.md` unless the project specifies
another location. Keep future changes in the feature specification until
implemented. Organize the linked documents by enduring capability.
Explain user journeys, domain rules,
data and state transitions, architecture, interfaces, dependencies, build
and operational constraints. Include examples, defaults, failure behaviour,
compatibility and enough detail to reconstruct an equivalent product.
Link authoritative schemas and reusable inputs. Make the specification
understandable without reading the implementation or earlier conversations.

Write in the present tense, as if the product already works this way.
Keep headings stable and put one behaviour per line. Use Git for change
history and keep implementation plans, assignments and progress out of
the product description. For removal, describe the resulting behaviour
where silence could mean either deletion or omission.

## Baseline

Use the [team](../../team/SKILL.md) with Full review and the project's
baseline investigation guidance. Use the reviewed project revision when
there is no configured remote target.

1. Use the latest trusted target when configured. Record the
   source revision and inventory every entry point, module and existing
   specification. Include background work, configuration and migrations.
2. Divide investigation among the team's relevant owners. Use the project's
   delegation rules, parallelize independent areas and assign one writer
   per document. Trace real inputs through outcomes and tests. Reuse good
   documentation, reconcile overlaps and link the result from the index.
3. Distinguish observed behaviour from intentional requirements. Ask the
   user about meaningful ambiguities. Report confirmed bugs separately.
   Leave production code unchanged.
4. Have fresh reviewers check both directions. Map the product inventory
   to the docs for omissions and check each documented contract against
   the running product, tests or source. Resolve unexplained mismatches.
5. Pick a representative journey across a real boundary with a failure
   case. Have independent QA prepare identical black-box checks for the
   original and a reconstruction. Give a fresh agent an isolated scratch
   workspace with only the product guide, declared dependencies and required
   non-code inputs. Withhold original code, history and evaluation tests.
   Compare results and refine the documents until the sample passes.
   Report coverage, gaps and any unavailable isolation or review. A sample
   only demonstrates the tested slice.
6. Present the baseline for human review. Route the approved documentation
   through the ordinary shipping policy. After integration record the approved
   full revision in project.yaml through the ordinary policy review.
   Baseline review is separate from feature approval and creates no tasks.
