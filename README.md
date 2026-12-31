# Dotfiles

Personal dotfiles and Nix system configurations, managed as a bare-style repo checked out directly into `~`.

## What's included

- **Nix flake** — NixOS system configs for multiple hosts (`dex`, `x`, `ptv`, `metabox`), Home Manager profiles, nix-on-droid, and custom packages. Uses the [dendritic pattern](https://github.com/vic/import-tree) with [flake-parts](https://github.com/hercules-ci/flake-parts) for auto-discovered modules.
- **Shell** — Zsh config, tmux, starship prompt, aliases and scripts in `bin/`.
- **Editors** — Neovim, VS Code, Zed.
- **Desktop** — Niri, Hyprland, waybar, rofi, swaync, yazi, Ghostty, kitty.
- **Media** — mpv with subs2srs, Plex, Jellyfin, Kodi.
- **macOS** — Aerospace, custom Engrammer keyboard layout, Homebrew Brewfile.

## Setup

Follow the [NixOS](./nix/nixos-install.md) install or [install Nix](https://nixos.org/download) into your current distribution

Run [dotinstall](./bin/dotinstall) to clone into your home directory:

```sh
curl -sL https://raw.githubusercontent.com/dlip/dotfiles/refs/heads/main/bin/dotinstall | bash
```

This clones the repo's `.git` into `~`, backs up any conflicting files to `~/.dotbackup`, then checks out.

## Project skills

The local [dlip plugin](.agents/marketplace/plugins/dlip) provides shared
commands. With Python 3.10+, kislyuk's `yq`, `jq` and Codex installed,
register the local marketplace once and install the plugin.

```sh
codex plugin marketplace add "$HOME/.agents/marketplace"
codex plugin add dlip@dotfiles
```

After updating the plugin, run the second command again and start a fresh
session. Installed updates apply to all projects. For harnesses without
plugin discovery, read the corresponding
[skill file](.agents/marketplace/plugins/dlip/skills) directly.

| Command | Purpose |
| --- | --- |
| `$dlip:project` | Show the current Git project's configuration |
| `$dlip:project setup` | Create or migrate project configuration and briefs |
| `$dlip:project check` | Check routing, dependencies and PM prerequisites without dispatch |
| `$dlip:design` | Review a proposal or document a baseline |
| `$dlip:pm run` / `status` | Supervise issues or report local state for projects with a tracker |
| `$dlip:team` | Check the Lead, give a task or explicitly request `ship` |

The [home config](.agents/project.yaml) and [team guidance](.agents/team/guidance.md)
apply to dotfiles. This project uses ordinary teams without a tracker or
worktrees. Shipping pushes only the current branch. See the
[configuration reference](.agents/marketplace/plugins/dlip/references/project.md)
for other projects. Run `python3 -B -m unittest discover -s "$HOME/.agents/marketplace/plugins/dlip/tests"`
to exercise the reader and disposable boards with Backlog.md installed.

## Home Manager

`nix/home/` contains the standalone `docker`, `coder`, and `cloudide` profiles; `docker-arm` reuses `docker.nix`. App configuration files are tracked directly in this repository rather than installed through Home Manager.

If using standalone nix, add a config to [nix/modules/homemanager.nix](nix/modules/homemanager.nix) then and to ~/.zshrc.local, replacing `CONFIG` with the name

```sh
export NIXCONFIG=CONFIG
```

Open a new shell and run this to switch:

```sh
nixconfig
```

