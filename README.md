# Dotfiles

Personal dotfiles and Nix system configurations, managed as a bare-style repo checked out directly into `~`.

## What's included

- **Nix flake** — NixOS system configs for multiple hosts (`dex`, `x`, `ptv`, `metabox`), Home Manager profiles, nix-on-droid, and custom packages. Uses the [dendritic pattern](https://github.com/vic/import-tree) with [flake-parts](https://github.com/hercules-ci/flake-parts) for auto-discovered modules.
- **Shell** — Zsh config, tmux, starship prompt, aliases and scripts in `bin/`.
- **Editors** — Neovim, VS Code, Zed.
- **Desktop** — Niri, Hyprland, waybar, rofi, swaync, yazi, Ghostty, kitty.
- **Media** — mpv with subs2srs, Plex, Jellyfin, Kodi.
- **macOS** — Aerospace, custom Engrammer keyboard layout, Homebrew Brewfile.
- **[Project skills](.agents/skills/README.md)**

## Setup

Follow the [NixOS](./nix/nixos-install.md) install or [install Nix](https://nixos.org/download) into your current distribution

Run [dotinstall](./bin/dotinstall) to clone into your home directory:

```sh
curl -sL https://raw.githubusercontent.com/dlip/dotfiles/refs/heads/main/bin/dotinstall | bash
```

This clones the repo's `.git` into `~`, backs up any conflicting files to `~/.dotbackup`, then checks out.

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

