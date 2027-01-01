# Private services on x

## Network and DNS

Register `x-lips.duckdns.org` with DuckDNS and reserve `192.168.0.21` on the current Wi-Fi network. Create local A records for **both** `auth.x-lips.duckdns.org` and `backlog.x-lips.duckdns.org` on each network.

| Clients | Address |
| --- | --- |
| x | 127.0.0.1 (configured by NixOS) |
| Wi-Fi LAN 192.168.0.0/24 | 192.168.0.21 |
| WireGuard 10.100.0.0/24 | 10.100.0.5 |
| Home LAN 10.10.0.0/24 | 10.100.0.5 via dex |

For the home LAN, configure routing to `10.100.0.5/32` via dex and allow TCP 443 forwarding and return traffic there. Leave WAN port forwarding off. The [DNS challenge](https://letsencrypt.org/docs/challenge-types/#dns-01-challenge) uses DuckDNS TXT records and needs no inbound Internet traffic.

## First activation

Stop any manual `backlog browser --host 0.0.0.0 -p 3000` with Ctrl+C in its terminal. The shared development port remains open and would bypass SSO.

Run the initializer once on x with access to the host's SOPS key. It adds the DuckDNS token, Argon2id password hash for `dane`, and three random keys to `nix/systems/x/secrets.yaml`. It preserves the host's other secrets and refuses to overwrite existing proxy credentials.

If you already initialized a separate `private-proxy.yaml`, run `bin/private-proxy-init --migrate` in place of the initialization command below. This keeps the original credentials and removes the separate file after verifying the merge. Skip initialization if the host file already contains the five proxy secrets.

The proxy is enabled when the host file contains `proxy-users` and extra services are enabled. Activating it accepts the [Let's Encrypt terms](https://letsencrypt.org/repository/).

```sh
cd ~
bin/private-proxy-init
nix eval .#nixosConfigurations.x.config.services.private-proxy.enable
# Expect true before switching
sudo nixos-rebuild switch --flake .#x
systemctl --user daemon-reload
systemctl --user start backlog.service
```

Wait for Authelia to start and initialize SQLite. In a private terminal, generate the authenticator entry once.

```sh
systemctl status authelia-proxy.service
(cd / && sudo -u authelia-proxy env \
  AUTHELIA_STORAGE_ENCRYPTION_KEY_FILE=/run/secrets/proxy-storage \
  /run/current-system/sw/bin/authelia storage user totp generate dane \
  --sqlite.path /var/lib/authelia-proxy/db.sqlite3 --issuer x-lips.duckdns.org)
```

Use the `secret` value from the printed URI for manual entry in your authenticator (time-based, SHA1, 6 digits, 30 seconds). Keep that URI private. Notifications stay in the private Authelia state directory. There is no email recovery.

## Check and maintain

- Check `systemctl status acme-order-renew-x-lips.duckdns.org.service caddy.service` and `systemctl --user status backlog.service`. The first certificate can take several minutes. Wait for a trusted certificate before entering credentials.
- Open [Backlog](https://backlog.x-lips.duckdns.org) from each network. A private window should redirect to the login portal. Verify password and TOTP, task editing and live updates. Check `ss -ltn` for loopback-only listeners on 6420 and 9091.
- Run `systemctl --user restart backlog` to discover new direct project directories under `~/code`. Symlinks are skipped. Existing registrations are retained. Use `backlog workspace list` or `backlog workspace remove <project>` from `~/code` to inspect or remove stale entries.
- To protect another loopback application, add `services.myapp.port = 8080;` inside `services.private-proxy` in `private-proxy.nix`. Add DNS overrides for `myapp.x-lips.duckdns.org` and rebuild. If the app requires loopback Host and Origin headers, also set `services.myapp.rewriteOrigin = true;`. The proxy derives the origin from the configured port.
- If the Wi-Fi profile or reservation changes, update the UUID or address in `private-proxy.nix`. Check the UUID with `nmcli -g GENERAL.CON-UUID device show wlp0s20f3`.
- Back up the encrypted `nix/systems/x/secrets.yaml` and the matching SOPS decryption key separately. Keep a protected SQLite backup with `sudo -u authelia-proxy sqlite3 /var/lib/authelia-proxy/db.sqlite3 ".backup /var/lib/authelia-proxy/db.backup"` and copy it to secure backup storage. Restoring the database requires the matching `proxy-storage` key.
- To replace a lost authenticator, repeat enrollment with `--force`, then restart Authelia to invalidate in-memory sessions. For a password reset, run `authelia crypto hash generate argon2`, edit the hash in `proxy-users` using `sops edit systems/x/secrets.yaml` from `~/nix` with the x decryption key, and rebuild. Preserve the storage key.
