---
description: Update home flake inputs, build NixOS, and show how to switch
model: opencode/deepseek-v4.1-flash-free#low
---

Work directly in the home-directory dotfiles checkout (`~`) regardless of where this command was invoked. Check Git status first and preserve existing user changes. Do not create a worktree, commit, or push.

1. Identify the current host with `hostname -s` and confirm it is a NixOS configuration in the home flake. If the target is unclear, ask which host to build.
2. From `~`, run `nix flake update`. If it succeeds, run `nixos-rebuild build --flake "$HOME#<host>"` as the current user, substituting the actual host name.
3. If the build fails, inspect the errors, make focused fixes to the home flake configuration, and retry the build. If blocked, report the cause and what is needed to proceed. Treat a http error from a cache as a blocker.
4. After a successful build, summarize the changes and show the exact `sudo nixos-rebuild switch --flake "$HOME#<host>"` command for the user to run. Never run sudo, activate the system, or operate on secrets yourself.

Additional context: $ARGUMENTS
