# Development stage

Read `config.development` from the [project reader](project.md#version-1).
Use this table for new plans, implementation and review. Stage sets the
amount of work to do, not who can approve it. Keep explicit project rules,
accepted criteria, required tests, independent reviews, holds and [issue
decisions](approvals.md). Never waive one by changing stage. If a prior
commitment is too expensive, propose a smaller scope for user approval.

| | `prototype` (default) | `alpha` | `production` |
| --- | --- | --- | --- |
| PM goal | Answer one question with the smallest working experiment. | Complete a usable feature and its common alternatives. | Preserve supported behaviour across releases. |
| Implementation | Prefer reversible shortcuts, existing tools and disposable fixtures. | Maintainable components and simple shared contracts. | Include compatibility, recovery and operational limits. |
| Tests | Exercise the changed path once through the real entry point. Add a focused check for a critical assumption. | Test affected components, common failures and neighbouring paths. | Run the release regression suite, failure cases and applicable performance budgets. |
| Independent review | Only for high risk or an explicit requirement. | QA for player/user-facing changes; technical review for shared contracts. | QA for all substantive changes; technical review for shared or high-impact changes. |
| Evidence | Result, shortest way to try it and known breakage. One representative capture for visual work. | Cover affected scenarios with reproducible inputs. | Retain a reproducible release comparison and coverage gaps. |
| Reflection | Note significant failures only. | Review at milestones. | Follow the project's release process. |

## Prototype stopping rule

**Move fast and break things that are cheap to replace.** The PM names the
question, the behaviour to preserve and the observation that would answer it.
Prefer a playable or usable result now over a framework for the next ten.
Don't schedule hardening, tooling or cleanup unless it unblocks this test.

Start Solo, or Focused when a specialist saves time. An owner can verify a
bounded change, including on a PM assignment. Show the result as soon as it
answers the question, even when the idea didn't work. Say what broke and
how to undo it. A negative experiment can answer a question; it cannot
satisfy an unmet delivery criterion. Never describe a preview as shipped.

**High risk** means a credible threat to persistent data, privacy, security,
other people's work, a critical shared path or an irreversible operation.
Isolate it, test the failure mode and require independent QA. Add independent
technical review for risky architecture or data boundaries. Use Full for
cross-system risks. If impact is unclear, establish the boundary first.
A change touching several files is not by itself high risk.

## Findings

- **Block** a failed required check, unmet criterion, missing required proof,
  credible high-risk failure or breakage that prevents the intended use.
  Include the failing case and consequence. Fix and recheck that case.
- **Report** an observed limitation outside that boundary. In prototype,
  cosmetic clipping or an unsupported input can travel with the demo.
  In alpha, a broken common alternative blocks; in production, a regression
  anywhere in the supported contract blocks.
- **Defer** speculative cases, generalization and unrelated cleanup. Don't
  create issues, request another review or delay delivery for these alone.

A user-requested fix or a new failure against the agreed scope reopens the
work. Otherwise stop once the necessary checks pass. Reuse unchanged proof.
Never suppress a failure, disable tests or change acceptance criteria to pass.
Explicit [retro settings](retro.md#after-shipping) still govern saved reports.
