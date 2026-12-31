---
name: design
description: "Use $dlip:design to draft feature specifications, reconcile approved changes and create linked issues, or baseline an existing project."
---

# Design

Read [project policy](../../references/project.md), affected pages of the
configured design guide and actual behaviour and tests. Keep established
behaviour, historical observations, proposals and user decisions distinct.
Select [Backlog.md](../../references/issues/backlog.md) or
[ordinary design](../../references/issues/none.md) from `issues.backend`.

For `$dlip:design <feature>` find existing proposals and work first. Draft
in chat or in a clearly marked backend proposal. Present the change,
compatibility, verification and unresolved decisions for review. Keep
unapproved edits separate from active approved specifications.

When the configured approver confirms the whole design, including in a
plain-language reply, follow the backend's approval procedure in the same
turn if `design.create_tasks_on_approval` is enabled. Otherwise create tasks
only when requested and supported. A question or choice about one detail
is insufficient. Preserve approved revisions on repeat approval. Never infer
permission to dispatch or publish. Pause affected work on changed scope.

For `$dlip:design baseline` use the [team](../team/SKILL.md) with Full
review and the project's baseline investigation guidance. Record the
approved full revision in project.yaml after integration through the normal
reviewed policy change. Never use a feature approval as baseline approval.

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

## $dlip:design baseline

1. Use the latest trusted target as the reference. Record the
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
   through the ordinary shipping policy. Record the approved revision.
   Baseline review is separate from feature approval and creates no tasks.
