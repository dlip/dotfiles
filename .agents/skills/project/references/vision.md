# Product vision

Use one optional `VISION.md` at the Git root. It describes who the product
serves, what they should experience and which trade-offs matter. Keep it
independent of the tracker and roadmap. Plans and shipped features can
provide evidence, but they do not automatically change the vision.

## Setup

If the file is missing, offer to create it independently of `ROADMAP.md`.
Wait for the user's choice. Preserve existing files, structure and links.
Check the path again before creating the file. Never follow a symlink,
replace a directory or overwrite concurrent edits.

Start with the user's stated intent and the project's established design.
Write a short, concrete example of the intended experience. Name the
principles that guide difficult choices, any agreed boundaries, and how
someone could tell whether the product delivers. Link to feature specifications.
Keep open questions distinct from decisions. Leave milestones, priorities,
live issues and implementation details to their own documents.

## Review

Read the local vision and compare it with the relevant product guidance,
roadmap and available evidence. Explain the intended outcome and flag
specific gaps or tensions. For example, identify a proposed shortcut that
would undermine a central user choice. Distinguish intent from verified
behaviour. If no vision exists, report that and use available context
without creating a file. Keep review read-only and launch no workers.

## Update

On an explicit request to create or revise the vision, apply the user's
agreed changes only. If the direction is unsettled, show the proposed
change and its consequences for the roadmap and specifications. Wait for explicit
approval before changing the direction. Preserve other edits, check links
and show the diff. Leave an unchanged file alone.

Report affected decisions separately. A vision change does not authorize
reprioritizing the roadmap, editing approved scope, dispatching or shipping.
