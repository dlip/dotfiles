---
name: design
description: "Use $design to draft a product change and turn user approval into dependent Backlog.md tasks. Use $design baseline for onboarding."
---

# Design the product

Read the project rules, design guide and team policy in `../team/SKILL.md`.
Use the system `backlog` CLI at the root of the primary checkout.
Preserve unrelated changes. Follow the project's normal shipping policy for board files.

## Writing a specification

Keep `docs/design/index.md` as a map of the product. Organize the linked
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

## $design baseline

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

## $design <feature>

1. Read the current behaviour and tests. Search existing Backlog documents,
   milestones and tasks before drafting. Use `backlog agent-instructions records`
   for local conventions. Keep the current product guide accurate.
2. Draft the proposed behaviour in chat or a clearly marked proposal under
   `backlog/docs/<feature>/` using `backlog doc create` or `backlog doc edit`.
   Reuse a stable folder and document IDs. Use the CLI for all records. Keep unapproved revisions separate
   from approved documents in active use. Show the scope, behaviour changes,
   compatibility, verification and unresolved decisions for review.
3. When the user approves the design, including in a plain-language reply,
   [create the Backlog tasks](#backlog-after-design-approval) in the same
   turn. Approval of a single choice or a question about the design is
   insufficient. If asked for an early breakdown, show it in chat or keep
   it in Backlog drafts labelled `review`.

## Backlog after design approval

1. **Match the approved scope.** Run `backlog doctor` and
   `backlog agent-instructions task-creation`. Search active, drafted,
   completed and archived work. Stop writes on unreadable or ambiguous
   records. Preserve existing IDs, history, owners, evidence and status.
   Save the reviewed specification as a Backlog document with the approval
   decision and scope. Use its ID and record the revision returned by
   `backlog doc view <id> --json` in the handoff.
2. **Choose deliverables.** Keep a small change as one task. Group larger
   designs under one milestone. Give each task one independently testable
   outcome. Prove uncertain behaviour with a representative slice before
   expanding. Separate shared contracts where needed. Keep independent
   work parallel and record shared writers or resources separately.
3. **Create or reconcile tasks.** Use `backlog task create` in **Approved**
   or promote matching drafts with `backlog draft promote <id>` after removing
   the review label. Use `backlog task edit` for existing work. Pass the
   current `--revision` when replacing fields. Link the shared design with
   `--doc`, cite the relevant section and add source paths with `--ref`.
   Include motivation, scope, preserved behaviour and observable criteria
   with repeated `--ac`. Give the smallest decisive checks, limits and
   required human decisions. Leave implementation planning to the owner.
4. **Record dependencies.** Use the requested priority, otherwise preserve
   existing values and default new tasks to P2. Set `--milestone` where
   grouped. Create prerequisites first and use their returned task IDs.
   Add direct prerequisites with `--dep` on creation or `--add-dep` on
   edit. Recheck IDs after promotion. Link already delivered work as
   evidence. Keep readiness derived from dependency completion.
5. **Check the board.** Run `backlog doctor`, `backlog task flow --json`
   and `backlog task list --ready --json`. Check missing IDs, cycles,
   duplicate outcomes, parallel paths and expected unlocks. Report task
   and document IDs, revisions, priorities, dependencies and first ready
   work. Repeated approval of unchanged scope must leave the board intact.

Approval alone ends with the board update. Keep the reviewed documents,
tasks and milestone together on the trusted target through the normal
shipping procedure. Leave dispatch to `$overseer run` and implementation to the assigned coordinator.

## Changes after approval

Pause affected assignments and preserve their work. Review the proposed
delta and identify all consumers of shared documents. Apply approved edits
with revision checks. Reconcile dependencies and acceptance criteria,
retain evidence for unchanged outcomes and give the overseer the revised
inputs. Resume the original assignment only after the target reflects
the new approval. Archive cancelled work unfinished. Reconsider affected
dependencies explicitly.
