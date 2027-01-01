{
  flake.modules.nixos.agent-container =
    {
      config,
      lib,
      pkgs,
      utils,
      ...
    }:
    let
      cfg = config.services.agent-container;
      state = "/var/lib/agent-container";
      home = "${state}/home";
      image = "${state}/home.ext4";
      view = "/run/agent-container-view";
      unit = "container@agent-container";
      mountUnit = "${utils.escapeSystemdPath home}.mount";
      devices = [
        "/dev/dri/renderD128"
      ]
      ++ lib.optionals cfg.nvidia [
        "/dev/dri/renderD129"
        "/dev/nvidia0"
        "/dev/nvidiactl"
        # NVIDIA's Wayland Vulkan driver opens this when creating the swapchain.
        "/dev/nvidia-modeset"
        "/dev/nvidia-uvm"
      ];
      viewer = pkgs.writeShellApplication {
        name = "agent-container";
        text = ''
          if [[ ! -S ${view}/desktop.sock ]]; then
            echo "Desktop unavailable. Check systemctl status ${unit}.service" >&2
            exit 1
          fi
          exec ${pkgs.tigervnc}/bin/vncviewer -SendClipboard=0 -AcceptClipboard=0 \
            -SendPrimary=0 -SetPrimary=0 -Shared=1 ${view}/desktop.sock
        '';
      };
    in
    {
      options.services.agent-container = {
        enable = lib.mkEnableOption "isolated agent development desktop";
        viewerUser = lib.mkOption { type = lib.types.str; };
        forwardOrca = lib.mkEnableOption "forwarding TCP 6768 to container Orca instead of host Orca";
        nvidia = lib.mkEnableOption "NVIDIA rendering alongside Intel graphics";
        memoryMax = lib.mkOption {
          type = lib.types.str;
          default = "16G";
        };
        homeSizeGiB = lib.mkOption {
          type = lib.types.ints.positive;
          default = 30;
          description = "Size of the sparse home image at first creation.";
        };
      };

      config = lib.mkIf cfg.enable {
        environment.systemPackages = [
          viewer
          (pkgs.makeDesktopItem {
            name = "agent-container";
            desktopName = "Agent Container";
            comment = "Open the isolated Orca desktop";
            exec = "agent-container";
            icon = "computer";
            categories = [ "Development" ];
          })
        ];
        boot.kernelModules = [ "loop" ];
        systemd.tmpfiles.rules = [ "d ${view} 0700 ${cfg.viewerUser} users -" ];

        # Never reformat an existing image. A failed mount must prevent container startup.
        systemd.services.agent-container-image = {
          unitConfig.RequiresMountsFor = state;
          serviceConfig = {
            Type = "oneshot";
            RemainAfterExit = true;
            StateDirectory = "agent-container";
            StateDirectoryMode = "0700";
            UMask = "0077";
          };
          path = [ pkgs.e2fsprogs ];
          script = ''
            if [[ ! -e ${image} ]]; then
              tmp=$(mktemp ${state}/home.XXXXXXXX)
              trap 'rm -- "$tmp"' EXIT
              truncate -s ${toString cfg.homeSizeGiB}G "$tmp"
              mkfs.ext4 -q -m 0 -E root_owner=1000:100 "$tmp"
              mv -T "$tmp" ${image}
              trap - EXIT
            fi
          '';
        };

        systemd.mounts = [
          {
            what = image;
            where = home;
            type = "ext4";
            options = "loop,nosuid,nodev,discard,nofail";
            requires = [ "agent-container-image.service" ];
            after = [ "agent-container-image.service" ];
          }
        ];

        systemd.services.${unit} = {
          bindsTo = [
            mountUnit
            "agent-container-network.service"
          ];
          after = [
            mountUnit
            "agent-container-network.service"
            "systemd-tmpfiles-setup.service"
          ];
          serviceConfig = {
            MemoryMax = cfg.memoryMax;
            MemorySwapMax = "2G";
            TasksMax = 4096;
          };
          preStart = lib.mkBefore ''
            ${pkgs.util-linux}/bin/mountpoint -q ${home}
            test "$(id -u ${lib.escapeShellArg cfg.viewerUser})" = 1000
            test -d ${view}

            # Seed nspawn's ephemeral root with a stable ID distinct from the host.
            declare root
            mkdir -p "$root/etc"
            ${config.systemd.package}/bin/systemd-id128 machine-id \
              --app-specific=3df98f5f89c4419c8ebf2a358aedc353 > "$root/etc/machine-id"
          '';
        };

        containers.agent-container = {
          autoStart = true;
          ephemeral = true;
          privateUsers = "pick";
          privateNetwork = true;
          # Keep the veth name stable and short enough for firewall interface matches.
          extraVeths.ve-agent = {
            hostAddress = "10.200.0.1";
            localAddress = "10.200.0.2";
          };
          extraFlags = [
            # NixOS mounts the host daemon socket even when the guest disables Nix.
            "--inaccessible=/nix/var/nix/daemon-socket/socket"
            # Keep UID 1000 stable on these mounts across ephemeral boots.
            "--bind=${home}:/home/agent:idmap"
            "--bind=${view}:${view}:idmap"
          ];
          allowedDevices = map (node: {
            inherit node;
            modifier = "rw";
          }) devices;
          bindMounts = lib.genAttrs devices (_: {
            isReadOnly = false;
          });
          config = import ../../systems/agent-container/configuration.nix {
            hostPkgs = pkgs;
            graphics = config.hardware.graphics;
            inherit view;
            inherit (cfg) nvidia;
          };
        };
      };
    };
}
