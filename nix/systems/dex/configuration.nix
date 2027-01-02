# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).
top@{ self, ... }:
{
  config,
  pkgs,
  lib,
  hostname,
  ...
}:
let
  extras = config.dex.extraServices.enable;
  ports = import ./services.nix;
  dex-services =
    if extras then
      ports
    else
      {
        inherit (ports)
          traefik
          syncthing
          webdav
          grafana
          prometheus
          gotify
          ;
      };
  downloader-services = lib.optionalAttrs extras (import ../downloader/services.nix);
  hermes-services = lib.optionalAttrs extras (import ../hermes-agent/services.nix);
  domain = "dex-lips.duckdns.org";
  wgPeerRule = "FORWARD -i wg0 -o wg0 -s 10.100.0.0/24 -d 10.100.0.0/24 -j ACCEPT";

  restic-dex = pkgs.writeShellScriptBin "restic-dex" ''
    export RESTIC_REPOSITORY="/media/backup/restic"
    export RESTIC_PASSWORD_FILE="${config.sops.secrets.restic-encryption.path}"

    ${pkgs.restic}/bin/restic $@
  '';
in
rec {
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
    (import ./extra-services.nix top { inherit domain; })
    self.modules.nixos.common
    self.modules.nixos.desktop
    self.modules.nixos.audio
    self.modules.nixos.japanese
    self.modules.nixos.printing
    self.modules.nixos.virtual-camera
    self.modules.nixos.usb-tools
    self.modules.nixos.laptop
    self.modules.nixos.docker
    # self.modules.nixos.xfce
    self.modules.nixos.notify-problems
    self.modules.nixos.ssmtp
    self.modules.nixos.sops
    self.modules.nixos.monitoring
    self.modules.nixos.restic-exporter
  ];

  # Media, home automation, cameras, personal apps, AI agents and the downloader.
  dex.extraServices.enable = true;

  assertions = [
    {
      assertion =
        config.services.restic.backups.dex.timerConfig.OnCalendar or null == "daily"
        && builtins.elem "/media/personal" (config.services.restic.backups.dex.paths or [ ]);
      message = "dex must back up /media/personal daily.";
    }
    {
      assertion =
        !extras
        || lib.all (name: config.containers.${name}.privateNetwork or false) [
          "downloader"
          "hermes-agent"
          "tony-agent"
        ];
      message = "dex agent and downloader containers must use private networks.";
    }
    {
      assertion =
        let
          prometheus = config.services.prometheus;
          node = prometheus.exporters.node;
        in
        prometheus.enable
        && node.enable
        && prometheus.listenAddress == "127.0.0.1"
        && node.listenAddress == "127.0.0.1"
        && lib.any (
          job:
          job.job_name == "node"
          && lib.any (group: builtins.elem "127.0.0.1:${toString node.port}" group.targets) job.static_configs
        ) prometheus.scrapeConfigs;
      message = "dex must scrape the local node exporter and keep monitoring listeners on loopback.";
    }
  ];

  fileSystems."/".device = lib.mkForce "/dev/mapper/cryptroot";

  console.keyMap = lib.mkForce (
    pkgs.writeText "us-ctrl-arrows.map" ''
      include "${pkgs.kbd}/share/keymaps/i386/qwerty/us.map.gz"
      control keycode 105 = F200
      control keycode 106 = F201
      control keycode 103 = F202
      control keycode 108 = F203
      string F200 = "\033[1;5D"
      string F201 = "\033[1;5C"
      string F202 = "\033[1;5A"
      string F203 = "\033[1;5B"
    ''
  );

  # Remote unlock
  boot.kernelParams = [ "rd.systemd.debug_shell=1" ];
  boot.initrd = {
    availableKernelModules = [ "e1000e" ];
    systemd = {
      network = {
        enable = true;
        networks."10-enp0s31f6" = {
          matchConfig.Name = "enp0s31f6";
          networkConfig.DHCP = "ipv4";
          # Wait until network interfaces have a routable address
          # https://wiki.archlinux.org/title/Systemd-networkd
          linkConfig.RequiredForOnline = "routable";
        };
      };
    };
    network = {
      enable = true;
      ssh = {
        enable = true;
        port = 2222;
        hostKeys = [ "/etc/secrets/initrd/ssh_host_ed25519_key" ];
        authorizedKeys = [
          ''command="systemctl default" ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFmyTiUXNyqb0qucoLjZ6EWJXIk8JqaPxkiz8yOylwkN dane@x''
        ];
      };
    };
  };

  services.resolved.enable = true;

  # Open ports in the firewall.
  networking.firewall.enable = true;
  networking.firewall.allowPing = true;
  networking.firewall.extraCommands = ''
    iptables -w -C ${wgPeerRule} 2>/dev/null || iptables -w -I ${wgPeerRule}
  '';
  networking.firewall.extraStopCommands = ''
    iptables -w -D ${wgPeerRule} 2>/dev/null || true
  '';

  networking.firewall.allowedTCPPorts = [
    443
    445
    139
    80
    22
    8000
    6443
    1234
  ];
  networking.firewall.allowedUDPPorts = [
    config.networking.wireguard.interfaces.wg0.listenPort
    137
    138
  ];

  services.displayManager.autoLogin = {
    enable = true;
    user = "tv";
  };

  # services.xserver.videoDrivers = ["nvidia"];

  hardware.graphics.enable = true;
  services.xserver.videoDrivers = [ "nvidia" ];
  hardware.nvidia = {
    # Modesetting is required.
    modesetting.enable = true;

    # Nvidia power management. Experimental, and can cause sleep/suspend to fail.
    # Enable this if you have graphical corruption issues or application crashes after waking
    # up from sleep. This fixes it by saving the entire VRAM memory to /tmp/ instead
    # of just the bare essentials.
    powerManagement.enable = false;

    # Fine-grained power management. Turns off GPU when not in use.
    # Experimental and only works on modern Nvidia GPUs (Turing or newer).
    powerManagement.finegrained = false;

    # Use the NVidia open source kernel module (not to be confused with the
    # independent third-party "nouveau" open source driver).
    # Support is limited to the Turing and later architectures. Full list of
    # supported GPUs is at:
    # https://github.com/NVIDIA/open-gpu-kernel-modules#compatible-gpus
    # Only available from driver 515.43.04+
    # Currently alpha-quality/buggy, so false is currently the recommended setting.
    open = false;

    # Enable the Nvidia settings menu,
    # accessible via `nvidia-settings`.
    nvidiaSettings = false;

    # Optionally, you may need to select the appropriate driver version for your specific GPU.
    package = config.boot.kernelPackages.nvidiaPackages.legacy_580;
  };

  hardware.enableAllFirmware = true;

  # systemd.services.mount-backup = {
  #   enable = true;
  #   description = "Mount backup";
  #
  #   after = [ "network.target" ];
  #   wantedBy = [ "multi-user.target" ];
  #   serviceConfig = {
  #     Type = "oneshot";
  #     User = "root";
  #     Group = "root";
  #   };
  #
  #   script =
  #     # bash
  #     ''
  #       UUID=""
  #       for ID in 8c4746b9-7ccb-4a94-8e72-502ea6ff4a49 05d74c77-c9f2-4101-af0b-b1c7141a4fd0; do
  #         if [ -e "/dev/disk/by-uuid/$ID" ]; then
  #           echo "found disk $ID"
  #           UUID=$ID
  #           break
  #         fi
  #       done
  #
  #       if [ "$UUID" == "" ]; then
  #         echo "backup device not found"
  #         exit 1
  #       fi
  #
  #
  #       if ! /run/wrappers/bin/mount | grep -q -wi "/media/backup"; then
  #          ${pkgs.cryptsetup}/bin/cryptsetup --key-file /root/lukskey luksOpen /dev/disk/by-uuid/$UUID backup
  #          /run/wrappers/bin/mount /dev/mapper/backup /media/backup
  #       fi
  #     '';
  # };

  hardware.uinput.enable = true;
  users.users.tv = {
    isNormalUser = true;
    extraGroups = [ "uinput" ];
  };

  users.users.ryoko = {
    isNormalUser = true;
    home = "/media/personal/ryoko";
    createHome = true;
    extraGroups = [ ];
  };

  users.users.neo = {
    isNormalUser = true;
    home = "/media/personal/neo";
    createHome = true;
    extraGroups = [ ];
  };

  users.users.dane = {
    isNormalUser = true;
    home = "/home/dane";
    createHome = true;
    extraGroups = [
      "wheel"
      "docker"
      "networkmanager"
      "dialout"
      "adbusers"
    ];
  };

  environment.systemPackages =
    with pkgs;
    groups.extra
    ++ [
      restic
      restic-dex
      switch-library-manager
      llmAgents.antigravity-cli
    ];

  # programs.steam = {
  #   enable = true;
  #   remotePlay.openFirewall = true; # Open ports in the firewall for Steam Remote Play
  #   dedicatedServer.openFirewall = true; # Open ports in the firewall for Source Dedicated Server
  #   localNetworkGameTransfers.openFirewall = true; # Open ports in the firewall for Steam Local Network Game Transfers
  # };
  # hardware.steam-hardware.enable = true;

  # services.sunshine = {
  #   enable = true;
  #   autoStart = true;
  #   capSysAdmin = true;
  #   openFirewall = true;
  #   package = pkgs.sunshine.override {
  #     cudaSupport = true;
  #   };
  # };

  services.webdav = {
    enable = true;
    user = "dane";
    group = "users";
    settings = {
      address = "0.0.0.0";
      port = 6060;
      permissions = "CRUD";
      users = [
        {
          username = "dane";
          password = "dane";
          directory = "/media/personal/dane/webdav";
        }
        {
          username = "chimahon";
          password = "chimahon";
          directory = "/media/personal/dane/chimahon";
        }
      ];
    };
  };

  sops.secrets.gotify-admin-pass = { };

  services.gotify = {
    enable = true;
    environment = {
      GOTIFY_SERVER_LISTEN_ADDRESS = "127.0.0.1";
      GOTIFY_SERVER_PORT = 8080;
      GOTIFY_DATABASE_DIALECT = "sqlite3";
      GOTIFY_DATABASE_CONNECTION = "/var/lib/gotify-server/data/gotify.db";
      GOTIFY_DEFAULTUSER_NAME = "admin";
    };
    environmentFiles = [ config.sops.secrets.gotify-admin-pass.path ];
  };

  # SparkyFitness enables its own PostgreSQL via the module when
  # database.createLocally is true (the default).
  services.postgresql.enable = true;
  # Keep using the existing PostgreSQL 16 cluster without SparkyFitness's pin.
  services.postgresql.package = lib.mkOverride 900 pkgs.postgresql_16;

  # services.flatpak.enable = true;
  # systemd.services.xboxdrv = {
  #   wantedBy = [ "multi-user.target" ];
  #   after = [ "network.target" ];
  #   serviceConfig = {
  #     Type = "forking";
  #     User = "root";
  #     ExecStart = ''${pkgs.xboxdrv}/bin/xboxdrv --daemon --detach --pid-file /var/run/xboxdrv.pid --dbus disabled --silent --deadzone 4000 --deadzone-trigger 10% --mimic-xpad-wireless'';
  #   };
  # };

  # services.k3s = {
  #   enable = true;
  #   extraFlags = "--no-deploy traefik";
  # };

  hardware.bluetooth.enable = true;
  networking.nat.enable = true;
  networking.nat.internalInterfaces = [
    "wg0"
    "ve-+"
  ];
  networking.nat.externalInterface = "enp0s31f6";

  sops.secrets.wireguard-key = { };
  networking.wireguard.interfaces = {
    # "wg0" is the network interface name. You can name the interface arbitrarily.
    wg0 = {
      # Determines the IP address and subnet of the server's end of the tunnel interface.
      ips = [ "10.100.0.1/24" ];

      # The port that WireGuard listens to. Must be accessible by the client.
      listenPort = 51820;

      # This allows the wireguard server to route your traffic to the internet and hence be like a VPN
      # For this to work you have to set the dnsserver IP of your router (or dnsserver of choice) in your clients
      postSetup = ''
        ${pkgs.iptables}/bin/iptables -t nat -A POSTROUTING -s 10.100.0.0/24 -o eth0 -j MASQUERADE
      '';

      # This undoes the above command
      postShutdown = ''
        ${pkgs.iptables}/bin/iptables -t nat -D POSTROUTING -s 10.100.0.0/24 -o eth0 -j MASQUERADE
      '';

      # Path to the private key file.
      #
      # Note: The private key can also be included inline via the privateKey option,
      # but this makes the private key world-readable; thus, using privateKeyFile is
      # recommended.
      # +YVMX+HXcyFsfxGWdWC+WdI6nUMkyMdtxsohVDJavlQ=
      privateKeyFile = config.sops.secrets.wireguard-key.path;

      # List of allowed peers.
      peers = [
        # g
        {
          publicKey = "AyT/WKTrPwaiCFLRx68Jz/isw4Rv/4PQ+y3qlNJ32HA=";
          allowedIPs = [ "10.100.0.3/32" ];
        }
        # flip
        {
          publicKey = "MLNoLlIYeq6F8NBwg/Cu95fwO7BiJbcTRq4dj5MLAzA=";
          allowedIPs = [ "10.100.0.4/32" ];
        }
        # x
        {
          publicKey = "lszSFzhXlH1JPG655cXOVawciMryUHTzQ3quh8fQnWc=";
          allowedIPs = [ "10.100.0.5/32" ];
        }
        # ptv
        {
          publicKey = "y1+RKIv+REkE/sSD1YEvSP/QQCZKeWKW+Qe9EE94oyU=";
          allowedIPs = [ "10.100.0.6/32" ];
        }
        # rmob
        {
          publicKey = "SjRIualgEpDnqE5ohIrYD+u7aeIz3zrVVwXHohenVmA=";
          allowedIPs = [ "10.100.0.7/32" ];
        }
        # nmob
        {
          publicKey = "jbH0waqo1y/nQEhwwQe8yA7WF/sXGa0jPjf6opv+BlQ=";
          allowedIPs = [ "10.100.0.8/32" ];
        }
        # y700
        {
          publicKey = "tUe0oJAilFQJCoBh9p64pqJM3ltdZEzfhOfKUzx5DmY=";
          allowedIPs = [ "10.100.0.9/32" ];
        }
      ];
    };
  };

  sops.secrets.traefik-env = {
    owner = "traefik";
    group = "traefik";
  };

  services.cron.systemCronJobs = [
    ''*/10 * * * * root eval "export `cat /var/run/secrets/traefik-env`" && ${pkgs.curl}/bin/curl http://www.duckdns.org/update/lips-home/$DUCKDNS_TOKEN''
  ];

  systemd.services.traefik.serviceConfig.EnvironmentFile = [ "/var/run/secrets/traefik-env" ];
  services.traefik = {
    enable = true;
    staticConfigOptions = {
      log.level = "DEBUG";
      api = {
        dashboard = true;
      };
      certificatesResolvers.letsencrypt.acme = {
        email = "danelipscombe@gmail.com";
        storage = "/var/lib/traefik/acme.json";
        dnsChallenge = {
          provider = "duckdns";
          delayBeforeCheck = 5;
          resolvers = [
            "1.1.1.1:53"
            "8.8.8.8:53"
          ];
        };
      };
      entryPoints = {
        web = {
          address = ":80";
          http.redirections.entrypoint = {
            to = "websecure";
            scheme = "https";
          };
        };
        websecure = {
          address = ":443";

          http.tls = {
            certResolver = "letsencrypt";
          };
        };
      };
    };
    dynamicConfigOptions = {
      http = {
        middlewares.ebook2audiobook-private.ipAllowList.sourceRange = [
          "10.100.0.0/24"
          "127.0.0.1/32"
          "::1/128"
        ];
        middlewares.cors.headers = {
          accessControlAllowOriginList = [ "*" ];
          accessControlAllowMethods = [ "*" ];
          accessControlAllowHeaders = [ "*" ];
          accessControlAllowCredentials = true;
        };
        routers = {
          traefik = {
            rule = "Host(`traefik.${domain}`)";
            service = "api@internal";
            tls = {
              domains = [
                {
                  main = "*.${domain}";
                }
              ];
              certResolver = "letsencrypt";
            };
          };
        }
        // pkgs.lib.attrsets.mapAttrs' (
          name: port:
          pkgs.lib.attrsets.nameValuePair "${name}" {
            rule = "Host(`${name}.${domain}`)";
            service = "${name}";
            middlewares = lib.optional (name == "ebook2audiobook") "ebook2audiobook-private" ++ [ "cors" ];
            tls = {
              domains = [
                {
                  main = "*.${domain}";
                }
              ];
              certResolver = "letsencrypt";
            };
          }
        ) (dex-services // downloader-services)
        // pkgs.lib.attrsets.mapAttrs' (
          name: port:
          pkgs.lib.attrsets.nameValuePair "hermes-${name}" {
            rule = "Host(`hermes-${name}.${domain}`)";
            service = "hermes-${name}";
            middlewares = [ "cors" ];
            tls = {
              domains = [
                {
                  main = "*.${domain}";
                }
              ];
              certResolver = "letsencrypt";
            };
          }
        ) (hermes-services)
        // pkgs.lib.attrsets.mapAttrs' (
          name: port:
          pkgs.lib.attrsets.nameValuePair "tony-${name}" {
            rule = "Host(`tony-${name}.${domain}`)";
            service = "tony-${name}";
            middlewares = [ "cors" ];
            tls = {
              domains = [
                {
                  main = "*.${domain}";
                }
              ];
              certResolver = "letsencrypt";
            };
          }
        ) (hermes-services);

        services =
          (pkgs.lib.attrsets.mapAttrs' (
            name: port:
            pkgs.lib.attrsets.nameValuePair "${name}" {
              loadBalancer.servers = [ { url = "http://127.0.0.1:${toString port}/"; } ];
            }
          ) dex-services)
          // (pkgs.lib.attrsets.mapAttrs' (
            name: port:
            pkgs.lib.attrsets.nameValuePair "${name}" {
              loadBalancer.servers = [
                { url = "http://${config.containers.downloader.localAddress}:${toString port}/"; }
              ];
            }
          ) downloader-services)
          // (pkgs.lib.attrsets.mapAttrs' (
            name: port:
            pkgs.lib.attrsets.nameValuePair "hermes-${name}" {
              loadBalancer.servers = [
                { url = "http://${config.containers.hermes-agent.localAddress}:${toString port}/"; }
              ];
            }
          ) hermes-services)
          // (pkgs.lib.attrsets.mapAttrs' (
            name: port:
            pkgs.lib.attrsets.nameValuePair "tony-${name}" {
              loadBalancer.servers = [
                { url = "http://${config.containers.tony-agent.localAddress}:${toString port}/"; }
              ];
            }
          ) hermes-services);
      };
    };
  };
  /*
    services.nginx = {
      enable = true;
      recommendedProxySettings = true;
      virtualHosts =
        (pkgs.lib.attrsets.mapAttrs'
          (name: port:
            pkgs.lib.attrsets.nameValuePair "${name}.${domain}" {
              locations."/" = {
                proxyPass = "http://127.0.0.1:${toString port}";
                proxyWebsockets = true;
              };
            })
          dex-services)
        // (pkgs.lib.attrsets.mapAttrs'
          (name: port:
            pkgs.lib.attrsets.nameValuePair "${name}.${domain}" {
              locations."/" = {
                proxyPass = "http://${config.containers.downloader.localAddress}:${toString port}";
              };
            })
          downloader-services);
    };
  */
  services.syncthing = {
    enable = true;
    openDefaultPorts = true;
    guiAddress = "0.0.0.0:8384";
    user = "dane";
    group = "users";
  };

  # sops.secrets.nextcloud-adminpass = {
  #   owner = "nextcloud";
  #   group = "nextcloud";
  # };

  # services.nextcloud = {
  #   enable = true;
  #   hostName = "nextcloud.${domain}";
  #   home = "/media/media/nextcloud";
  #   config = {
  #     dbtype = "pgsql";
  #     dbuser = "nextcloud";
  #     dbhost = "/run/postgresql"; # nextcloud will add /.s.PGSQL.5432 by itself
  #     dbname = "nextcloud";
  #     adminpassFile = config.sops.secrets.nextcloud-adminpass.path;
  #     adminuser = "root";
  #   };
  #   extraApps = {
  #     calendar = pkgs.fetchzip {
  #       sha256 = "Coug3YUX4YsArzbdSzMBYRrGYak9eDK9bHmc/5u6GXY=";
  #       url = "https://github.com/nextcloud-releases/calendar/releases/download/v4.3.3/calendar-v4.3.3.tar.gz";
  #     };
  #     notes = pkgs.fetchzip {
  #       sha256 = "WwhDqywqIisDEsEbl6AfC1e47XvAMIauRyvnHhtymE4=";
  #       url = "https://github.com/nextcloud-releases/notes/releases/download/v4.7.2/notes.tar.gz";
  #     };
  #     texteditor = pkgs.fetchzip {
  #       sha256 = "Wvd5FhB0kAokaezqBK2QpfIDZgCVjmt1QO2SwSMJs2Y=";
  #       url = "https://github.com/nextcloud-releases/files_texteditor/releases/download/v2.15.0/files_texteditor.tar.gz";
  #     };
  #     tasks = pkgs.fetchzip {
  #       sha256 = "pbcw6bHv1Za+F351hDMGkMqeaAw4On8E146dak0boUo=";
  #       url = "https://github.com/nextcloud/tasks/releases/download/v0.14.5/tasks.tar.gz";
  #     };
  #   };
  # };

  # services.postgresql = {
  #   enable = true;
  #   ensureDatabases = ["nextcloud"];
  #   ensureUsers = [
  #     {
  #       name = "nextcloud";
  #       ensurePermissions."DATABASE nextcloud" = "ALL PRIVILEGES";
  #     }
  #   ];
  # };

  # # ensure that postgres is running *before* running the setup
  # systemd.services."nextcloud-setup" = {
  #   requires = ["postgresql.service"];
  #   after = ["postgresql.service"];
  # };

  services.grafana.settings.server = {
    domain = "${domain}";
    root_url = "https://grafana.${domain}";
  };

  sops.secrets.restic-encryption = { };
  environment.etc.restic-ignore.text = ''
    .cache
    .Cache
    /var/lib/docker
    /var/lib/frigate
    .rustup
    .spago
    .vscode
    Dropbox
    Google Drive
    Temp
    VirtualBox VMs
    node_modules
  '';
  systemd.services.restic-backups-dex.unitConfig.RequiresMountsFor = [ "/media/personal" ];
  services.restic.backups = {
    dex = {
      paths = [
        "/home"
        "/root"
        "/var/lib"
        "/media/personal"
      ];
      repository = "/media/backup/restic";
      passwordFile = config.sops.secrets.restic-encryption.path;
      pruneOpts = [
        "--retry-lock=5m"
        "--keep-daily 7"
        "--keep-weekly 4"
      ];
      extraBackupArgs = [
        "--exclude-file=/etc/restic-ignore"
        "--verbose=1"
        "--retry-lock=5m"
      ];
      timerConfig = {
        OnCalendar = "daily";
        Persistent = true;
      };
    };
  };

  services.samba = {
    enable = true;
    settings = {
      global = {
        workgroup = "WORKGROUP";
        "server string" = "${hostname}";
        "netbios name" = "${hostname}";
        security = "user";
        #use sendfile = yes
        #max protocol = smb2
        "guest account" = "nobody";
        "map to guest" = "bad user";
      };
      homes = {
        browsable = "no";
        writable = "yes";
      };
      media = {
        path = "/media/media";
        browsable = "yes";
        "read only" = "no";
        "guest ok" = "no";
        "create mask" = "0644";
        "directory mask" = "0755";
      };
      media2 = {
        path = "/media/media2";
        browsable = "yes";
        "read only" = "no";
        "guest ok" = "no";
        "create mask" = "0644";
        "directory mask" = "0755";
      };
      personal = {
        path = "/media/personal";
        browsable = "yes";
        "read only" = "no";
        "guest ok" = "no";
        "veto files" = "/services/";
        "create mask" = "0644";
        "directory mask" = "0755";
      };
      games = {
        path = "/media/games";
        browsable = "yes";
        "read only" = "no";
        "guest ok" = "no";
        "create mask" = "0644";
        "directory mask" = "0755";
      };
    };
  };

  # Enable the OpenSSH daemon.
  services.openssh.enable = true;

  services.kanata = {
    enable = false;
    keyboards = {
      laptop = {
        devices = [ "/dev/input/by-path/platform-i8042-serio-0-event-kbd" ];
        config = builtins.readFile ../../keymaps/kanata/engram.kbd;
      };
    };
  };

  # services.vikunja = {
  #   enable = true;
  #   frontendScheme = "https";
  #   frontendHostname = "vikunja.${domain}";
  # };

  system.stateVersion = "23.05"; # Did you read the comment?
}
