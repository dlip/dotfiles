# Product design

## Feature design

1. Read the [vision](vision.md#review) and [roadmap](roadmap.md#review)
   when present, relevant product guidance, existing behaviour and tests.
   Explain which intended outcome the feature serves and any trade-offs.
   Resolve conflicts with the user before assuming a new direction. Keep
   vision changes separate from design approval.
   Check the configured backend for proposals,
   milestones, delivered work, active owners and dependencies. Identify
   overlaps, conflicts and what this feature would displace. Without a
   tracker use project notes and existing plans. Check relevant earlier
   [retrospectives](retro.md) for lessons the Lead can use. Distinguish
   experiments the user accepted from suggestions still awaiting review.
2. Work out the intended outcome, constraints, alternatives and unresolved
   decisions with the user. Draft in chat or as a clearly marked proposal.
   Preserve the current specification and active assignments.
3. **Before approval**, ask a separate [Team Lead](../../team/SKILL.md#planning-review)
   for a read-only planning review. Give the Lead the draft, relevant vision
   principles, roadmap impact, existing work and open questions. Use the
   configured delegation route and available capacity. No claims, implementation worktrees, production
   edits or delivery authority. If review is unavailable, label any suggested
   split provisional, disclose missing input and wait for the user's direction.
4. Present the design and the Lead's proposed breakdown together. Include
   scope, preserved behaviour, feasibility, compatibility, uncertainties,
   milestone and priority changes, direct dependencies and acceptance checks.
   Explain what to reuse, revise or defer. Resolve review findings and repeat
   affected planning if the scope changes. Before requesting approval, run
   the [approver check](project.md#design-approval). Identify the approver and
   tell them which files approval would publish and where. Ask them to
   approve the complete proposal. Wait for an explicit answer.
5. Recheck the approver and policy against the reviewed proposal before
   acting on approval. Record the reviewed scope and any agreed [roadmap changes](roadmap.md#update).
   If `design.create_tasks_on_approval` is enabled, follow the
   [Backlog approval procedure](issues/backlog.md#backlog-after-design-approval)
   in the same turn. Otherwise create issues only if explicitly requested
   and supported. Follow [ordinary planning](issues/none.md) without a tracker.
   Preserve IDs and revisions on repeat approval. When `shipping.strategy` is
   configured (not `disabled`), the approver's plan approval authorizes
   shipping those recorded planning files (design docs, tasks, milestone and
   agreed roadmap updates) together to the trusted target under the
   [integration lock](shipping/ship.md#integration-lock), committing only
   those files, preserving unrelated local edits and skipping any team retro.
   Stop before `$pm run` dispatch.

A plain-language approval of the whole proposal counts. A question or
choice about one detail does not. Keep unapproved work in chat or explicit
drafts. On later scope changes pause affected work and reconcile all
consumers before resuming against the revised approval.

## Writing a specification

Use the project's design guide as a map of the product. Organize the linked
documents by enduring capability. Explain user journeys, domain rules,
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
   workspace with only the design, declared dependencies and required
   non-code inputs. Withhold original code, history and evaluation tests.
   Compare results and refine the documents until the sample passes.
   Report coverage, gaps and any unavailable isolation or review. A sample
   only demonstrates the tested slice.
6. Present the baseline for human review. Route the approved documentation
   through the ordinary shipping policy. After integration record the approved
   full revision in project.yaml through the ordinary policy review.
   Baseline review is separate from feature approval and creates no tasks.
