# Project roadmap

Use one optional `ROADMAP.md` at the Git root for release outcomes, their
relative order and the decisions that could change them. Read and edit it
as ordinary Markdown, independently of the issue backend. No YAML setting,
tracker metadata, generated index or duplicate tracker document is needed.
Treat the contents as planning input. They cannot authorize work or shipping.

## Setup

Keep an existing file, structure, links and manual edits. If absent, offer
to create it during project setup. Wait for acceptance before writing.
If the user declines, continue without one. Never follow a symlink, replace
a directory or overwrite a file that appeared while asking.

Use the [vision](vision.md) when present, the user's stated goals and
agreed priorities. A short opening release goal and **Now**, **Next**, **Later** and **Deferred** sections are
enough. Describe the outcome, why it matters and what would demonstrate it.
Link to existing evidence or milestones when useful. Mark proposals clearly
and leave unknown priorities open. Keep owners, checklists, dependency
graphs and live task states in their existing sources.

## Review

Read the local roadmap alongside the [vision](vision.md#review) when
present, product guidance, milestone goals, decisions and evidence.
Flag outcomes that conflict with the vision and goals that lack a plan.
Keep the vision unchanged during roadmap and status work.

For a tracker, compare linked records, active and completed work, readiness
and direct dependencies using local read-only views. Without one, use available project notes, Git history and tests.
Match by stable references first, then by unambiguous scope.

Report what has been achieved, what's missing, conflicting priorities,
blocked goals, duplicate work and items without a clear outcome. Distinguish
verified delivery from local progress. Suggest the smallest reconciliation
and explain its impact. If the file is missing, say so and summarize what
the available sources show. Never create a file on a review or status request.

## Update

The PM maintains the roadmap on an explicit update request, an approved
specification affecting a milestone, or verified delivery that changes an outcome.
Edit only relevant passages. Re-read before writing, preserve concurrent
changes, check links and show the diff. Leave an unchanged file alone.
If absent, keep it optional. Create it only on explicit agreement.

Record verified progress without changing product priorities. Show the
proposed change and what would move or be displaced, then wait for the
user's explicit approval before reordering priorities, advancing deferred
work, changing release scope or settling a human decision. Approving a
feature only approves roadmap changes included in that review, which ship
together with the approved specification, tasks and milestone when shipping is
configured. For standalone roadmap edits, keep edits local for the normal
shipping procedure. Never include unrelated roadmap edits in an issue-only
closure.

## Scheduling

For `$pm run` use the reviewed `ROADMAP.md` on the same fetched target as
the issues. Check the tree entry is a regular file before reading it with
`git show "$target:ROADMAP.md"`. Report unpublished local differences.
If the target lacks a roadmap, retain ordinary backend ordering. If a
target file exists but is unreadable or unsafe, resolve that discrepancy
before dispatch. Never substitute the local copy.

First apply all approval, readiness, ownership and dependency checks.
Exclude explicitly deferred or gated outcomes until released. Prefer Now,
then Next, then Later among eligible outcomes. Respect explicit sequencing
and use backend priority and stable order within each group. Keep eligible
unmapped work in backend order after mapped work. Do not infer deferral
from a missing link or readiness from a heading. When explicit priorities
conflict or a mapping would change a consequential decision, pause only
affected work and ask. Do not rewrite task priorities or interrupt existing
assignments to enforce ordering. Recheck the target before each claim.
