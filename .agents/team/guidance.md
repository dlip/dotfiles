# Dotfiles team

Read the [project rules](../../AGENTS.md) and [repository map](../../README.md).
Keep the home checkout usable across machines. Protect private and unrelated
files. Leave sudo, activation, secret operations and system changes to the user.
For `nixupdate`, follow the [repository alias](../../AGENTS.md#aliases) through
an unprivileged build and provide the switch command. Use separate temporary
directories outside the home checkout. Never create or use worktrees here.

## Route the work

The Lead owns scope, interface decisions, integration, acceptance
and the shared [Git allowlist](../../.gitignore). Update it for additions
and deletions following existing wildcards. Give each worker only the paths
and operations needed for this task.

| Brief | Responsibility |
| --- | --- |
| [Packages](briefs/packages.md) | Flake inputs and lock, overlays, package builds and executable contracts |
| [Systems](briefs/systems.md) | Host composition, NixOS services, Home Manager and nix-on-droid profiles |
| [Tools](briefs/tools.md) | Shell environment, command-line utilities, bootstrap and container scripts |
| [Applications](briefs/applications.md) | Desktop, editor, terminal and media settings, plugins and agent workflows |
| [QA](briefs/qa.md) | Independent outcome and regression checks, read-only |
| [Technical review](briefs/review.md) | Independent interface, compatibility and risk review, read-only |

### Scheduling example

For a change to Pi Roam's `--public-host` support, Packages
owns both `flake.lock` and the shared overlay in `nix/modules/pkgs.nix`.
Systems can inspect existing host settings while Packages checks the CLI.
After review of the flag, default and omitted-value behavior, the package
install check and service argument changes can proceed together. Wait for
both before comparing the built executable with the unit's `ExecStart`.
The service is disabled in `nix/systems/x/extra-services.nix`. Use an
isolated enabled evaluation to check arguments and preserve the host default.

## Shipping

Respect the [coding alias](../skills/coding/SKILL.md#aliases). Review the
task diff and ask before applying suggested improvements. Wait for the user's
decision on those edits. Check the fork point and outgoing range even for
a new branch. Exclude agent co-author trailers. Reuse an existing task commit
on retry. Push only the verified current branch, including main when checked
out, with `git push --no-follow-tags origin "HEAD:refs/heads/$branch"`.
Skip an already synchronized push. Verify the exact remote ref with
`git ls-remote --heads origin`. Never merge, open a PR or switch branches.
