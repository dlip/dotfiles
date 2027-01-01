{
  config,
  lib,
  pkgs,
  ...
}:
let
  # SOPS leaves top-level key names visible before decryption.
  hasProxySecrets = lib.any (lib.hasPrefix "proxy-users:") (
    lib.splitString "\n" (builtins.readFile config.sops.defaultSopsFile)
  );
  wifi = "wlp0s20f3";
  profile = "4c0ecb61-8930-42fb-93e7-f10bc414840d";
  # Other Wi-Fi networks can use the same subnet. Check the connection UUID too.
  wifiRule = pkgs.writeShellScript "proxy-wifi-rule" ''
    set -eu
    iptables=${pkgs.iptables}/bin/iptables
    rule=(-i ${wifi} -s 192.168.0.0/24 -d 192.168.0.21 -p tcp --dport 443 -j nixos-fw-accept)
    while "$iptables" -w -C nixos-fw "''${rule[@]}" 2>/dev/null; do
      "$iptables" -w -D nixos-fw "''${rule[@]}"
    done
    if [[ $1 == "${profile}" ]]; then
      "$iptables" -w -I nixos-fw "''${rule[@]}"
    fi
  '';
  dispatcher = pkgs.writeShellScript "proxy-wifi-dispatcher" ''
    [[ $1 == "${wifi}" ]] || exit 0
    case "$2" in
      up) ${wifiRule} "$CONNECTION_UUID" ;;
      pre-down|down) ${wifiRule} "" ;;
    esac
  '';
in
{
  services.private-proxy = {
    enable = config.x.extraServices.enable && hasProxySecrets;
    domain = "x-lips.duckdns.org";
    user = "dane";
    services.backlog = {
      port = 6420;
      backendOrigin = "http://127.0.0.1:6420";
    };
  };

  networking = lib.mkIf config.services.private-proxy.enable {
    firewall.extraCommands = ''
      # Insert before the blanket accepts for trusted interfaces (Waydroid and NordVPN).
      ip46tables -I nixos-fw ! -i lo -p tcp --dport 443 -j nixos-fw-refuse
      iptables -w -I nixos-fw -i wg0 -s 10.100.0.0/24 -d 10.100.0.5 -p tcp --dport 443 -j nixos-fw-accept
      iptables -w -I nixos-fw -i wg0 -s 10.10.0.0/24 -d 10.100.0.5 -p tcp --dport 443 -j nixos-fw-accept
      # A firewall reload does not trigger a NetworkManager up event.
      if ${pkgs.systemd}/bin/systemctl is-active --quiet NetworkManager.service; then
        ${wifiRule} "$(${pkgs.networkmanager}/bin/nmcli -g GENERAL.CON-UUID device show ${wifi} || true)"
      fi
    '';
    networkmanager.dispatcherScripts = [
      { source = dispatcher; }
      {
        source = dispatcher;
        type = "pre-down";
      }
    ];
  };
}
