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

The [dlip plugin](.agents/marketplace/plugins/dlip) shares project, PM and team workflows across
Codex, Claude Code, Antigravity CLI and Pi. The project reader uses Python
3.10+, kislyuk's `yq` and `jq`. Run the commands for your client once from
the dotfiles checkout.

```sh
# Codex
codex plugin marketplace add "$HOME/.agents/marketplace"
codex plugin add dlip@dotfiles

# Claude Code
claude plugin marketplace add "$HOME/.agents/marketplace"
claude plugin install dlip@dotfiles

# Antigravity CLI
agy plugin install "$HOME/.agents/marketplace/plugins/dlip"

# Pi
pi install "$HOME/.agents/marketplace/plugins/dlip"
```

Start a fresh session. Codex uses `$dlip:` as shown below. Claude Code,
Antigravity and Pi use `/dlip:`, for example `/dlip:project check` or
`/dlip:pm status`. The [Pi extension](.agents/marketplace/plugins/dlip/extensions/dlip.js)
reads the same Markdown and registers only the namespaced commands.

Pi loads the local package in place. After updating the shared skills, refresh
the installed copies with `codex plugin add dlip@dotfiles`, the Antigravity
install command above or `claude plugin update dlip@dotfiles` for a new
plugin version. To test local Claude Code changes without updating the cache,
use `claude --plugin-dir "$HOME/.agents/marketplace/plugins/dlip"`.

| Command | Purpose |
| --- | --- |
| `$dlip:project` | Show the current Git project's configuration |
| `$dlip:project setup` | Configure the project and offer missing vision and roadmap files |
| `$dlip:project check` | Check routing, dependencies and PM prerequisites without dispatch |
| `$dlip:pm vision` | Review intended outcomes and flag conflicts with current plans |
| `$dlip:pm vision update` | Record explicitly agreed changes to product direction |
| `$dlip:pm roadmap` | Review priorities and highlight gaps without editing |
| `$dlip:pm roadmap update` | Reconcile verified progress and approved changes |
| `$dlip:pm design <feature>` | Review a proposal and the team's breakdown together before approval |
| `$dlip:pm baseline` | Document existing behaviour without creating issues |
| `$dlip:pm status` | Report local progress, blockers and decisions by outcome |
| `$dlip:pm run` | Dispatch eligible, approved work in roadmap order when a tracker is configured |
| `$dlip:team` | Check the Lead, give a task or explicitly request `ship` |
| `$dlip:team retro [issue-id]` | Save a feature or session retrospective |
| `$dlip:pm retro [milestone]` | Review recurring problems and earlier experiments across teams |

At the Git root, [VISION.md](.agents/marketplace/plugins/dlip/references/vision.md)
describes the intended experience and [ROADMAP.md](.agents/marketplace/plugins/dlip/references/roadmap.md)
orders milestones. Both files are optional and work independently with or
without a tracker. You can edit them directly. The PM consults them before
design review and needs your approval to change direction, scope or priority. Task status stays with the issue tracker.
The old `$dlip:design` entry delegates to PM design and baseline commands.

[Retrospectives](.agents/marketplace/plugins/dlip/references/retro.md)
save Markdown under `retros/` in the primary checkout. Explicit team and PM
reports work with or without a tracker. Set `retros.after_ship` in
`.agents/project.yaml` to `manual` (default), `substantial` or `all`.
Automatic reports cover only work led through `$dlip:team`. The original
Lead includes feedback and fixes after verified shipping and before cleanup.
Reports are committed and pushed automatically in the primary checkout when
shipping is configured. PM milestone retros remain manual.

The [home config](.agents/project.yaml) and [team guidance](.agents/team/guidance.md)
apply to dotfiles. This project uses ordinary teams without a tracker or
worktrees. Shipping pushes only the current branch. See the
[configuration reference](.agents/marketplace/plugins/dlip/references/project.md)
for other projects. Run `python3 -B -m unittest discover -s "$HOME/.agents/marketplace/plugins/dlip/tests"`
to exercise the reader and disposable boards with Backlog.md installed.
Run `node --test "$HOME/.agents/marketplace/plugins/dlip/tests/pi.test.js"`
to check Pi command routing.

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

