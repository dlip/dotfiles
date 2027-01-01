{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (config.services.agent-container) forwardOrca;
  nft = "${pkgs.nftables}/bin/nft";
  wifi = "wlp0s20f3";
  profile = "4c0ecb61-8930-42fb-93e7-f10bc414840d";
  wifiAccess = pkgs.writeShellScript "agent-container-wifi" ''
    set -eu
    ${nft} flush set inet agent_container wifi
    if [[ $1 == "${profile}" ]]; then
      ${nft} 'add element inet agent_container wifi { "${wifi}" }'
    fi
  '';
  dispatcher = pkgs.writeShellScript "agent-container-dispatch" ''
    [[ $1 == "${wifi}" ]] || exit 0
    ${nft} list table inet agent_container >/dev/null 2>&1 || exit 0
    case "$2" in
      up) ${wifiAccess} "$CONNECTION_UUID" ;;
      pre-down|down) ${wifiAccess} "" ;;
    esac
  '';
  rules = pkgs.writeText "agent-container.nft" ''
    destroy table inet agent_container
    table inet agent_container {
      chain incoming {
        type filter hook input priority -10; policy accept;
        iifname "ve-agent" ct state established,related accept
        iifname "ve-agent" drop
      }

      ${lib.optionalString forwardOrca ''
        set wifi { type ifname; }
        chain route_orca {
          type nat hook prerouting priority dstnat - 10; policy accept;
          iifname @wifi ip saddr 192.168.0.0/24 ip daddr 192.168.0.21 tcp dport 6768 dnat ip to 10.200.0.2
          iifname "wg0" ip saddr { 10.100.0.0/24, 10.10.0.0/24 } ip daddr 10.100.0.5 tcp dport 6768 dnat ip to 10.200.0.2
        }
      ''}

      chain transit {
        type filter hook forward priority -10; policy accept;
        iifname "ve-agent" meta nfproto != ipv4 drop
        iifname "ve-agent" ip saddr != 10.200.0.2 drop
        iifname "ve-agent" ct state established,related accept
        iifname "ve-agent" ip daddr {
          0.0.0.0/8, 10.0.0.0/8, 100.64.0.0/10, 127.0.0.0/8,
          169.254.0.0/16, 172.16.0.0/12, 192.168.0.0/16, 198.18.0.0/15,
          224.0.0.0/4, 240.0.0.0/4
        } drop
        oifname "ve-agent" ct state established,related accept
        ${lib.optionalString forwardOrca ''oifname "ve-agent" ct status dnat ip daddr 10.200.0.2 tcp dport 6768 accept''}
        oifname "ve-agent" drop
      }

      chain outgoing {
        type nat hook postrouting priority srcnat; policy accept;
        ip saddr 10.200.0.2 oifname != "ve-agent" masquerade
      }
    }
  '';
in
{
  services.agent-container = {
    enable = config.x.extraServices.enable;
    viewerUser = "dane";
    forwardOrca = false;
    nvidia = true;
    memoryMax = "16G";
    homeSizeGiB = 30;
  };

  boot.kernel.sysctl."net.ipv4.ip_forward" = lib.mkIf config.services.agent-container.enable 1;
  networking.networkmanager = lib.mkIf config.services.agent-container.enable {
    unmanaged = [ "interface-name:ve-agent" ];
    dispatcherScripts = lib.optionals forwardOrca [
      { source = dispatcher; }
      {
        source = dispatcher;
        type = "pre-down";
      }
    ];
  };

  # Filtering runs before Docker's iptables FORWARD policy and stays installed
  # across firewall reloads. Stop the container before removing these rules.
  systemd.services.agent-container-network = lib.mkIf config.services.agent-container.enable {
    after = [
      "firewall.service"
      "docker.service"
      "NetworkManager.service"
    ];
    path = [
      pkgs.iptables
      pkgs.networkmanager
    ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };
    script = ''
      ${nft} -f ${rules}
      ${lib.optionalString forwardOrca ''${wifiAccess} "$(nmcli -g GENERAL.CON-UUID device show ${wifi} || true)"''}
      for dir in -i -o; do
        iptables -w -C FORWARD "$dir" ve-agent -j ACCEPT 2>/dev/null ||
          iptables -w -I FORWARD "$dir" ve-agent -j ACCEPT
      done
    '';
    postStop = ''
      for dir in -i -o; do
        iptables -w -D FORWARD "$dir" ve-agent -j ACCEPT 2>/dev/null || true
      done
      ${nft} destroy table inet agent_container
    '';
  };
}
