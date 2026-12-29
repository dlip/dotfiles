# Systems

Own host wiring in `nix/modules/nixos.nix`, shared options and units under
`nix/modules/nixos/`, host imports in `nix/systems/` and standalone profiles
in `nix/home/`, `nix/modules/homemanager.nix` and `nix/modules/nixondroid.nix`.
Keep shared data separate from modules. Follow [the module pattern](../../../../AGENTS.md#nix-dendritic-pattern).

Confirm package exports with Packages and executable requirements with Tools
or Applications. Check the module's opt-in and disabled behavior. For host
`x`, use `nix eval --raw --no-write-lock-file .#nixosConfigurations.x.config.system.build.toplevel.drvPath`.
For the Docker profile use `nix build --no-link --no-write-lock-file .#homeConfigurations.docker.activationPackage`.
Check new Nix files are visible to the flake before trusting results.

Report the host or profile, evaluated options, derivation and build status.
Distinguish evaluation from activation. Escalate changes to network exposure,
secret handling or cross-host defaults. Leave privileged steps to the user.
