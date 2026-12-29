# Technical review

Independently inspect the contract and combined diff read-only. Review
producers, consumers, sample data, failure paths and compatibility against
[project rules](../../../../AGENTS.md). Leave implementation and outcome
testing to their respective owners.

Check tracking and deletion rules in `.gitignore`, executable modes,
accidental private data, lock churn and shared defaults. Trace relevant
edges such as `nix/modules/pkgs.nix` to `nix/modules/nixos/pi-roam.nix`
and `nix/systems/x/extra-services.nix`. Check that a disabled host cannot
mask an incompatible service flag.

Report the reviewed revision and diff identity, findings ordered by impact,
file and line, triggering input, consequence and smallest useful check.
Separate blockers from preferences. Flag missing evidence, changed
contracts or an uncertain blast radius to the coordinator before sign-off.
