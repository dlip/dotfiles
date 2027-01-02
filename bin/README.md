# Bin

## Nix maintenance

Run from `~`. Add new Nix files to Git (or use `git add -N`) before checking.

- `nixosconfig` builds and switches the current host immediately. Use `nixosconfig --boot` to activate on the next boot instead. Other arguments pass through to `nixos-rebuild`.
- `nixupdate --check` evaluates the active NixOS hosts, Home Manager profiles, exported packages and VM test across both architectures. It does not update inputs or build the systems.
- `nixupdate` updates the lockfile, refreshes dependency hashes for changed local package inputs, checks everything, builds this host, compares it with `/run/current-system` and prints the switch command. It never activates the build.
- `nixupdate --resume` skips the lockfile update but retries the hash refresh against `HEAD`. Use after fixing a failure or to build with the existing lockfile.
- `nix build --no-link .#checks.x86_64-linux.monitoring-loopback` runs the two-machine exporter isolation test (requires KVM).
- `nix-hash-update --dry-run` previews dependency hash changes without editing package files.
- `nix fmt -- --check` reports formatting and lint issues without writing changes. `nix fmt` formats tracked Nix, shell and Python files in `flake.nix`, `nix/` and `bin/`. Limit either command by appending paths, e.g. `nix fmt -- --check bin/nixupdate`.

`nix flake check` without `--no-build` can build every native host and package as well as the VM test.

## Homebrew management

- `brew-install` Install programs in Brewfile
- `brew-save` Run after `brew install foo` to add to Brewfile
- `brew-upgrade` Upgrade installed programs
- `brew-cleanup` Run after removing programs from the Brewfile to uninstall them
