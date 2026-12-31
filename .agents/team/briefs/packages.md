# Packages

Own source pins in `flake.nix` and `flake.lock`, the overlay and per-system
exports in `nix/modules/pkgs.nix`, and derivations and patches in `nix/pkgs/`.
Prefer a source-only flake input and pass `src` via `callPackage`. Keep one
writer for the lock and overlay even when several packages change.

Agree with Systems on attribute names, supported systems, executable paths,
flags and defaults. Check downstream consumers before changing a wrapper.
For Pi Roam, `nix build --no-link --no-write-lock-file .#pi-roam` exercises
the install check for `--public-host` in `nix/pkgs/pi-roam/package.nix`.
Use the affected output on a supported platform.

Return the pin and lock delta, platform, build result, output identity and
observed CLI behavior. Escalate unexpected input churn, unsupported targets,
source mismatches or a breaking interface before dependent work proceeds.
