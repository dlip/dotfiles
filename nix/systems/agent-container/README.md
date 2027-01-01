# Agent Container on x

Apply the host configuration from the home checkout, then open **Agent Container** from the application menu or run the viewer.

```sh
sudo nixos-rebuild switch --flake ~/.#x
agent-container
```

The container starts at boot. Allow a few seconds for the desktop to appear. Closing the viewer leaves Orca running. The normal Orca launcher still runs as `dane` with access to your personal session. Use **Agent Container** for isolated work.

## First login

- Sign into Orca and Codex inside the viewer. Use the container's Firefox for sign-in links. Use separate, repository-scoped Git credentials and clone projects into `~/code` inside the container. Nothing is copied from the host account.
- Press **Alt+Enter** for a terminal, **Alt+O** to reopen Orca, **Alt+F** for fullscreen and **Alt+Shift+Q** to close a window.
- Remote clients connect to **host Orca** at `192.168.0.21:6768` on the configured Wi-Fi or `10.100.0.5:6768` over WireGuard. These sessions run as `dane`. Orca handles authentication independently of Authelia.
- To switch remote clients to the container, enable Orca's LAN listener there, set `services.agent-container.forwardOrca = true;` in `nix/systems/x/agent-container.nix`, rebuild and pair clients with the container. The host can reach the container directly at `10.200.0.2:6768` in either mode. There is no VNC network listener.
- Run `nvidia-offload vulkaninfo --summary` and `nvidia-offload vkcube --wsi wayland` inside the agent terminal to check the RTX 3050 Ti. Use `nvidia-offload godot` or `nvidia-offload cargo run` for Vulkan projects. Sway uses Intel for compositing and falls back to software if necessary.

## Isolation and storage

The container runs an unprivileged `agent` account in a private user namespace. Its read-only Nix store is shared with x. The host daemon socket is masked, so projects requiring `nix develop` or `devenv` need their tools added to the container configuration. The host kernel and GPU drivers are shared. Prefer a VM for hostile workloads.

Only the agent home and a private viewer socket directory are explicitly shared for the desktop. The viewer disables clipboard synchronization in both directions. The host firewall blocks new container connections to the host and private IPv4 ranges, and blocks IPv6 forwarding from the container. Public internet access is enabled.

The root filesystem resets on restart. The home persists in `/var/lib/agent-container/home.ext4`, a sparse 30 GiB image on the host's root filesystem. This limit is set at creation. Monitor free space on both filesystems because the image grows with use. Back up the image only with its filesystem unmounted. The container has a 16 GiB memory limit and 2 GiB swap limit.

## Maintenance

The container keeps the same machine ID across restarts on x. At the first startup after switching from random IDs, the desktop backs up a matching previous-boot Orca lock as `~/.config/orca/orcad.lock.before-stable-id` inside the agent home. Orca handles subsequent restarts itself. A PID can be reused after a restart, so never kill a process based on the PID in an old lock.

```sh
systemctl status container@agent-container.service agent-container-network.service
sudo journalctl -b -u container@agent-container.service
sudo machinectl shell agent@agent-container
sudo systemctl restart container@agent-container.service
sudo systemctl stop container@agent-container.service
sudo systemctl start container@agent-container.service
```

From the agent terminal, check `df -h /home/agent` and `systemctl --user status agent-desktop`. Use `journalctl --user -u agent-desktop` for desktop startup errors. If the hardware or network changes, check the render nodes with `ls -l /dev/dri/by-path` and the Wi-Fi profile with `nmcli -g GENERAL.CON-UUID device show wlp0s20f3`.
