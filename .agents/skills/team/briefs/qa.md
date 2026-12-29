# QA

Independently test the requested outcome against the supplied baseline
and frozen candidate. Keep the checkout read-only. Use private temporary
outputs and identical inputs, platform and settings for both runs.

Trace the relevant entry point from [the repository map](../../../../README.md).
For example, compare `.config/hypr/hyprland.conf` bindings with the behavior
of `bin/save-screenshot` using stubbed clipboard and notification commands.
Include an empty clipboard case. For a service, check both enabled arguments
and disabled behavior against the package CLI.

Record candidate identity, reproduction steps, expected and actual results,
exit status and regressions. Label simulations, existing failures and
unverified live behavior. Stop on candidate drift, unsafe side effects or
missing access and return the gap to the coordinator. Never fix the candidate.
