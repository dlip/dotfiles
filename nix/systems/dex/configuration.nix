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
  dex-services = import ./services.nix;
  downloader-services = import ../downloader/services.nix;
  hermes-services = import ../hermes-agent/services.nix;
  domain = "dex-lips.duckdns.org";

  romm-queue-worker = name: {
    description = "RomM ${name} queue worker";
    wantedBy = [ "multi-user.target" ];
    inherit (config.systemd.services.romm-worker) after requires environment;
    serviceConfig = config.systemd.services.romm-worker.serviceConfig // {
      ExecStart = "${config.services.romm.package}/bin/${name}";
    };
  };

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
    self.modules.nixos.common
    self.modules.nixos.komf
    # self.modules.nixos.xfce
    self.modules.nixos.notify-problems
    self.modules.nixos.ssmtp
    self.modules.nixos.sops
    self.modules.nixos.monitoring
    self.modules.nixos.restic-exporter
    self.inputs.tududi.nixosModules.default
    self.inputs.sparkyfitness.nixosModules.sparkyfitness
    self.inputs.hermes-agent.nixosModules.default
    self.inputs.storyteller.nixosModules.default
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

  sops.secrets."hermes-env".restartUnits = [ "container@hermes-agent.service" ];
  containers.hermes-agent = {
    ephemeral = true;
    autoStart = true;
    privateNetwork = true;
    hostAddress = "10.1.1.1";
    localAddress = "10.1.1.2";
    config =
      import ../hermes-agent/configuration.nix
        {
          settings = {
            agent.reasoning_effort = "low";
            model = {
              provider = "custom:litellm";
              default = "gpt-6.2-sol";
              base_url = "https://litellm.${domain}/v1";
            };
            providers.litellm = {
              base_url = "https://litellm.${domain}/v1";
              api_mode = "codex_responses";
              key_env = "OPENAI_API_KEY";
            };
            image_gen = {
              model = "fal-ai/gpt-image-2";
              use_gateway = "false";
            };
            display = {
              tool_progress = "all";
            };
            webapp.public_url = "https://hermes-webapp.${domain}";
            dashboard.trusted_proxies = [ "10.1.1.1" ];
          };
          mcpServers.tududi = {
            url = "https://tududi.${domain}/api/mcp";
            headers.Authorization = "Bearer \${TUDUDI_API_KEY}";
            timeout = 180;
          };
        }
        top
        {
          inherit pkgs config;
        };
    bindMounts = {
      "/run/secrets/hermes-env" = {
        hostPath = config.sops.secrets."hermes-env".path;
        isReadOnly = true;
      };
      "/var/lib/hermes" = {
        hostPath = "/media/personal/services/hermes";
        isReadOnly = false;
      };
      "/var/lib/hermes/workspace/Books" = {
        hostPath = "/media/personal/dane/Books";
        isReadOnly = false;
      };
      "/var/lib/hermes/workspace/Library" = {
        hostPath = "/media/media2/Books";
        isReadOnly = false;
      };
    };
  };

  sops.secrets."tony-env".restartUnits = [ "container@tony-agent.service" ];
  containers.tony-agent = {
    ephemeral = true;
    autoStart = true;
    privateNetwork = true;
    hostAddress = "10.1.1.3";
    localAddress = "10.1.1.4";
    config =
      import ../hermes-agent/configuration.nix
        {
          settings = {
            agent.reasoning_effort = "low";
            model = {
              provider = "custom:litellm";
              default = "gpt-6.2-sol";
              base_url = "https://litellm.${domain}/v1";
            };
            providers.litellm = {
              base_url = "https://litellm.${domain}/v1";
              api_mode = "codex_responses";
              key_env = "OPENAI_API_KEY";
            };
            image_gen = {
              model = "fal-ai/gpt-image-2";
              use_gateway = "false";
            };
            webapp.public_url = "https://tony-webapp.${domain}";
            dashboard.trusted_proxies = [ "10.1.1.3" ];
          };
          mcpServers.tududi = {
            url = "https://tududi.${domain}/api/mcp";
            headers.Authorization = "Bearer \${TUDUDI_API_KEY}";
            timeout = 180;
          };
          mcpServers.sparkyfitness = {
            url = "https://sparkyfitness.${domain}/mcp";
            headers.Authorization = "Bearer \${SPARKYFITNESS_API_KEY}";
            timeout = 180;
          };
        }
        top
        {
          inherit pkgs config;
        };
    bindMounts = {
      "/run/secrets/hermes-env" = {
        hostPath = config.sops.secrets."tony-env".path;
        isReadOnly = true;
      };
      "/var/lib/hermes" = {
        hostPath = "/media/personal/services/tony";
        isReadOnly = false;
      };
      "/var/lib/hermes/workspace" = {
        hostPath = "/media/personal/dane/notes/vault";
        isReadOnly = false;
      };
      "/var/lib/hermes/Books" = {
        hostPath = "/media/personal/dane/Books";
        isReadOnly = false;
      };
      "/var/lib/hermes/Library" = {
        hostPath = "/media/media2/Books";
        isReadOnly = false;
      };
    };
  };

  sops.secrets.litellm-env.restartUnits = [ "litellm.service" ];
  services.litellm = {
    enable = true;
    port = dex-services.litellm;
    environment = {
      CHATGPT_TOKEN_DIR = "/var/lib/litellm";
      CHATGPT_AUTH_FILE = "chatgpt-auth.json";
    };
    environmentFile = config.sops.secrets.litellm-env.path;
    settings = {
      model_list = [
        {
          model_name = "gpt-6.2-sol";
          model_info.mode = "responses";
          litellm_params.model = "chatgpt/gpt-6.2-sol";
          litellm_params.reasoning_effort = "low";
        }
        {
          model_name = "gpt-6.1-sol";
          model_info.mode = "responses";
          litellm_params.model = "chatgpt/gpt-6.1-sol";
        }
        {
          model_name = "gpt-5.6-sol";
          model_info.mode = "responses";
          litellm_params.model = "chatgpt/gpt-5.6-sol";
        }
        {
          model_name = "gpt-5.6-terra";
          model_info.mode = "responses";
          litellm_params.model = "chatgpt/gpt-5.6-terra";
        }
        {
          model_name = "gpt-5.6-luna";
          model_info.mode = "responses";
          litellm_params.model = "chatgpt/gpt-5.6-luna";
        }
        {
          model_name = "gpt-5.5";
          model_info.mode = "responses";
          litellm_params.model = "chatgpt/gpt-5.5";
        }
        {
          model_name = "gpt-5.4";
          model_info.mode = "responses";
          litellm_params.model = "chatgpt/gpt-5.4";
        }
        {
          model_name = "gpt-5.4-mini";
          model_info.mode = "responses";
          litellm_params.model = "chatgpt/gpt-5.4-mini";
        }
        {
          model_name = "stable-diffusion";
          model_info.mode = "image_generation";
          litellm_params = {
            model = "fal_ai/fal-ai/stable-diffusion-v35-medium";
            api_key = "os.environ/FAL_AI_API_KEY";
          };
        }
      ];
    };
  };

  systemd.services.mokuro-reader = {
    description = "Mokuro reader";

    wantedBy = [ "multi-user.target" ];

    serviceConfig = {
      Type = "simple";
      WorkingDirectory = pkgs.mokuro-reader;
      ExecStart = "${pkgs.nodejs}/bin/node build";

      Restart = "always";
      RestartSec = 2;

      # Improve reliability
      DynamicUser = true;
      ProtectSystem = "strict";
      ProtectHome = true;
      PrivateTmp = true;
    };

    # Let it bind only localhost
    after = [ "network.target" ];
  };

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
      antigravity-cli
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

  services.komf = {
    enable = true;
  };

  sops.secrets.tududi-session-secret = {
    owner = "tududi";
    group = "tududi";
  };
  sops.secrets.tududi-user-password = {
    owner = "tududi";
    group = "tududi";
  };

  services.tududi = {
    enable = true;
    port = 3004;
    host = "127.0.0.1";
    adminEmail = "admin@${domain}";
    sessionSecretFile = config.sops.secrets.tududi-session-secret.path;
    adminPasswordFile = config.sops.secrets.tududi-user-password.path;
    allowedOrigins = [
      "http://127.0.0.1:3004"
      "https://tududi.${domain}"
    ];
    trustProxy = true;
    featureFlags = {
      mcp = true;
      calendar = true;
      habits = true;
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

  sops.secrets.miniflux-admin = { };

  services.miniflux = {
    enable = true;
    config = {
      LISTEN_ADDR = "127.0.0.1:8090";
      CREATE_ADMIN = 1;
      FETCHER_ALLOW_PRIVATE_NETWORKS = 1;
    };
    adminCredentialsFile = config.sops.secrets.miniflux-admin.path;
  };

  sops.secrets.karakeep-env = { };
  environment.etc."karakeep/overrides.env".text = ''
    INFERENCE_SUPPORTS_STRUCTURED_OUTPUT=false
  '';
  systemd.services.karakeep-workers.serviceConfig.EnvironmentFile = lib.mkAfter [
    "/etc/karakeep/overrides.env"
  ];
  systemd.services.karakeep-web.serviceConfig.EnvironmentFile = lib.mkAfter [
    "/etc/karakeep/overrides.env"
  ];
  services.karakeep = {
    enable = true;
    package = pkgs.karakeep;
    extraEnvironment = {
      PORT = "${toString dex-services.karakeep}";
      HOST = "127.0.0.1";
      INFERENCE_TEXT_MODEL = "openai/gpt-oss-120b:free";
      INFERENCE_IMAGE_MODEL = "openai/gpt-oss-120b:free";
      # LiteLLM's ChatGPT/Codex adapter currently returns an empty Responses
      # payload for Karakeep's structured-output request format.
      INFERENCE_SUPPORTS_STRUCTURED_OUTPUT = "false";
      INFERENCE_ENABLE_AUTO_SUMMARIZATION = "true";
    };
    environmentFile = config.sops.secrets."karakeep-env".path;
  };

  # SparkyFitness enables its own PostgreSQL via the module when
  # database.createLocally is true (the default).
  services.postgresql.enable = true;
  # Keep using the existing PostgreSQL 16 cluster without SparkyFitness's pin.
  services.postgresql.package = lib.mkOverride 900 pkgs.postgresql_16;

  sops.secrets.romm-env = {
    restartUnits = [
      "romm.service"
      "romm-worker.service"
      "romm-scans-worker.service"
      "romm-streaming-worker.service"
      "romm-scheduler.service"
      "romm-watcher.service"
    ];
  };
  services.romm = {
    enable = true;
    environmentFile = config.sops.secrets.romm-env.path;
    port = 8087;
    redis.port = 6380;
    dataDir = "/media/games/romm";
    nginx.virtualHost = "romm.${domain}";
    extraEnvironment = {
      ROMM_BASE_URL = "https://romm.${domain}";
      ROMM_SESSION_SECURE_COOKIE = "true";
      HASHEOUS_API_ENABLED = "true";
      ROM_CONVERTO_ENABLED = "true";
      ROM_CONVERTO_TIMEOUT = "5400";
      HLTB_API_ENABLED = "true";
    };
  };
  services.nginx.virtualHosts."romm.${domain}".listen = [
    {
      addr = "127.0.0.1";
      port = dex-services.romm;
    }
  ];
  systemd.services.romm-scans-worker = romm-queue-worker "romm-scans-worker";
  systemd.services.romm-streaming-worker = romm-queue-worker "romm-streaming-worker";
  systemd.services.romm.preStart = lib.mkAfter ''
    ${config.services.romm.package.pythonEnv}/bin/python <<'PY'
    import os
    from pathlib import Path
    import yaml

    path = Path(os.environ["ROMM_BASE_PATH"]) / "config/config.yml"
    settings = yaml.safe_load(path.read_text()) if path.exists() else {}
    settings = settings or {}
    converto = settings.setdefault("converto", {})
    converto.setdefault("platform_formats", {}).update({
        "psx": "chd",
        "ps2": "chd",
        "psp": "chd",
        "saturn": "chd",
        "segacd": "chd",
        "dc": "chd",
        "ngc": "rvz",
        "wii": "rvz",
        "switch": "nsz",
    })
    temporary = path.with_suffix(".yml.tmp")
    temporary.write_text(yaml.safe_dump(settings, sort_keys=False))
    temporary.replace(path)
    PY
  '';

  sops.secrets.sparkyfitness-env = { };
  services.sparkyfitness = {
    enable = true;
    backendPackage = lib.mkForce (
      self.inputs.sparkyfitness.packages.${pkgs.system}.sparkyfitness-server.overrideAttrs (old: {
        doCheck = false;
        # pnpmDeps = old.pnpmDeps.overrideAttrs {
        #   outputHash = "sha256-X4rEfgxFWYkFvbR723oV2RMA+L6JOTIfhQtsPd6Eh8U=";
        # };
      })
    );
    frontendPackage = lib.mkForce (
      self.inputs.sparkyfitness.packages.${pkgs.system}.sparkyfitness-frontend.overrideAttrs (_: {
        doCheck = false;
      })
    );
    frontendUrl = "https://sparkyfitness.${domain}";
    environmentFile = config.sops.secrets."sparkyfitness-env".path;
    nginx.virtualHost = "sparkyfitness.${domain}";
  };
  # SparkyFitness brings up its own nginx for the frontend + API proxy.
  # Route it to a non-standard port so it doesn't conflict with Traefik.
  services.nginx.defaultListen = [
    {
      addr = "127.0.0.1";
      port = 3011;
    }
  ];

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

  services.audiobookshelf = {
    enable = true;
    port = 13378;
  };

  # # Reserve the old IDs while files outside the app state still use them.
  # users.groups.ebook2audiobook.gid = 964;
  # users.users.ebook2audiobook = {
  #   isSystemUser = true;
  #   uid = 969;
  #   group = "ebook2audiobook";
  #   description = "Reserved ebook2audiobook UID";
  # };
  #
  # users.groups.ebook2audiobook-web = { };
  # users.users.ebook2audiobook-web = {
  #   isSystemUser = true;
  #   group = "ebook2audiobook-web";
  #   home = "/var/lib/ebook2audiobook";
  # };
  #
  # systemd.services.ebook2audiobook = {
  #   description = "ebook2audiobook web UI";
  #   wantedBy = [ "multi-user.target" ];
  #   wants = [ "network-online.target" ];
  #   after = [ "network-online.target" ];
  #   environment = {
  #     HOME = "/var/lib/ebook2audiobook";
  #     DO_NOT_TRACK = "1";
  #   };
  #   serviceConfig = {
  #     ExecStart = lib.getExe pkgs.ebook2audiobook;
  #     User = "ebook2audiobook-web";
  #     Group = "ebook2audiobook-web";
  #     StateDirectory = "ebook2audiobook";
  #     StateDirectoryMode = "0700";
  #     WorkingDirectory = "/var/lib/ebook2audiobook";
  #     Restart = "on-failure";
  #     RestartSec = "30s";
  #   };
  # };

  services.mosquitto = {
    enable = true;
    listeners = [
      {
        address = "127.0.0.1";
        port = 1883;
        omitPasswordAuth = true;
        acl = [ "topic readwrite #" ];
        settings.listener_allow_anonymous = true;
      }
    ];
  };

  # Add frigate-tapo-env to secrets.yaml with the Tapo camera account:
  # FRIGATE_TAPO_FRONT_DOOR_HOST=192.0.2.10
  # FRIGATE_TAPO_BACK_DOOR_HOST=192.0.2.11
  # FRIGATE_TAPO_FRONT_DOOR_USER=front-door-camera-account
  # FRIGATE_TAPO_FRONT_DOOR_PASSWORD=url-encoded-password
  # FRIGATE_TAPO_BACK_DOOR_USER=back-door-camera-account
  # FRIGATE_TAPO_BACK_DOOR_PASSWORD=url-encoded-password
  sops.secrets.frigate-tapo-env = { };
  services.nginx.virtualHosts."frigate.${domain}".listen = [
    {
      addr = "127.0.0.1";
      port = 8971;
    }
  ];
  services.frigate = {
    enable = true;
    hostname = "frigate.${domain}";
    # The camera values are supplied at runtime by the SOPS environment file.
    preCheckConfig = ''
      export FRIGATE_TAPO_FRONT_DOOR_HOST=192.0.2.1
      export FRIGATE_TAPO_BACK_DOOR_HOST=192.0.2.2
      export FRIGATE_TAPO_FRONT_DOOR_USER=viewer
      export FRIGATE_TAPO_FRONT_DOOR_PASSWORD=password
      export FRIGATE_TAPO_BACK_DOOR_USER=viewer
      export FRIGATE_TAPO_BACK_DOOR_PASSWORD=password
    '';
    settings = {
      mqtt = {
        enabled = true;
        host = "127.0.0.1";
      };
      ffmpeg.hwaccel_args = "preset-nvidia";
      tls.enabled = false;
      detectors.cpu.type = "cpu";
      cameras.c200_front_door = {
        ffmpeg.inputs = [
          {
            path = "rtsp://{FRIGATE_TAPO_FRONT_DOOR_USER}:{FRIGATE_TAPO_FRONT_DOOR_PASSWORD}@{FRIGATE_TAPO_FRONT_DOOR_HOST}:554/stream2";
            roles = [ "detect" ];
          }
          {
            path = "rtsp://{FRIGATE_TAPO_FRONT_DOOR_USER}:{FRIGATE_TAPO_FRONT_DOOR_PASSWORD}@{FRIGATE_TAPO_FRONT_DOOR_HOST}:554/stream1";
            roles = [ "record" ];
          }
        ];
        detect = {
          width = 640;
          height = 360;
          fps = 5;
        };
        record = {
          enabled = true;
          motion.days = 7;
          alerts.retain = {
            days = 14;
            mode = "motion";
          };
          detections.retain = {
            days = 14;
            mode = "motion";
          };
        };
        snapshots = {
          enabled = true;
          retain.default = 14;
        };
      };
      cameras.c200_back_door = {
        ffmpeg.inputs = [
          {
            path = "rtsp://{FRIGATE_TAPO_BACK_DOOR_USER}:{FRIGATE_TAPO_BACK_DOOR_PASSWORD}@{FRIGATE_TAPO_BACK_DOOR_HOST}:554/stream2";
            roles = [ "detect" ];
          }
          {
            path = "rtsp://{FRIGATE_TAPO_BACK_DOOR_USER}:{FRIGATE_TAPO_BACK_DOOR_PASSWORD}@{FRIGATE_TAPO_BACK_DOOR_HOST}:554/stream1";
            roles = [ "record" ];
          }
        ];
        detect = {
          width = 640;
          height = 360;
          fps = 5;
        };
        record = {
          enabled = true;
          motion.days = 7;
          alerts.retain = {
            days = 14;
            mode = "motion";
          };
          detections.retain = {
            days = 14;
            mode = "motion";
          };
        };
        snapshots = {
          enabled = true;
          retain.default = 14;
        };
      };
    };
  };

  systemd.services.frigate = {
    wants = [ "mosquitto.service" ];
    after = [ "mosquitto.service" ];
    serviceConfig.EnvironmentFile = lib.mkAfter [ config.sops.secrets.frigate-tapo-env.path ];
  };

  systemd.tmpfiles.rules = [
    "d /media/media2/frigate 0750 frigate frigate -"
  ];
  fileSystems."/var/lib/frigate" = {
    device = "/media/media2/frigate";
    fsType = "none";
    options = [
      "bind"
      "x-systemd.requires-mounts-for=/media/media2"
    ];
  };

  services.home-assistant = {
    enable = true;
    package = pkgs.home-assistant.overrideAttrs {
      doCheck = false;
      doInstallCheck = false;
    };
    customComponents = with pkgs.home-assistant-custom-components; [
      frigate
    ];
    extraComponents = [
      # Components required to complete the onboarding
      "esphome"
      "met"
      "radio_browser"
      "cast"
      "hue"
      "ipp"
      "brother"
      "google_translate"
      "device_tracker"
      "mqtt"
      "stream"
      "media_source"
      # Recommended for fast zlib compression
      # https://www.home-assistant.io/integrations/isal
      "isal"
    ];
    config = {
      # Includes dependencies for a basic setup
      # https://www.home-assistant.io/integrations/default_config/
      default_config = { };
      automation = [
        {
          alias = "Sunset light on";
          description = "";
          triggers = [
            {
              trigger = "sun.sunset";
              options = {
                offset = {
                  days = 0;
                  hours = 0;
                  minutes = 0;
                  seconds = 0;
                };
                offset_type = "before";
              };
            }
          ];
          conditions = [ ];
          actions = [
            {
              action = "light.turn_on";
              metadata = { };
              target = {
                device_id = "4cb83a9de6f40102cb598290a9f0ea72";
              };
              data = { };
            }
          ];
          mode = "single";
        }
        {
          description = "";
          mode = "single";
          triggers = [
            {
              trigger = "sun.sunset";
              options = {
                offset = {
                  hours = 3;
                  minutes = 0;
                  seconds = 0;
                  days = 0;
                };
                offset_type = "after";
              };
            }
          ];
          conditions = [ ];
          actions = [
            {
              action = "light.turn_off";
              metadata = { };
              target = {
                device_id = "4cb83a9de6f40102cb598290a9f0ea72";
              };
              data = { };
            }
          ];
          alias = "Evening light off";
        }
      ];
      http = {
        use_x_forwarded_for = true;
        trusted_proxies = [
          "127.0.0.1"
          "::1"
        ];
      };
    };
  };

  services.actual = {
    enable = true;
    settings = {
      port = 5006;
    };
  };

  # Storyteller: audiobook/ebook alignment platform. Not in nixpkgs, so run
  # the published Docker image via oci-containers. Binds to 127.0.0.1 only;
  # Traefik proxies https://storyteller.${domain} to it (see services.nix).
  # sops.secrets.storyteller-env = { };
  # virtualisation.oci-containers = {
  #   backend = "docker";
  #   containers.storyteller = {
  #     image = "registry.gitlab.com/storyteller-platform/storyteller:latest";
  #     ports = [ "127.0.0.1:8001:8001" ];
  #     volumes = [ "/media/personal/services/storyteller:/data:rw" ];
  #     # storyteller-env supplies STORYTELLER_SECRET_KEY (openssl rand -base64 32).
  #     environmentFiles = [ config.sops.secrets.storyteller-env.path ];
  #   };
  # };

  sops.secrets.storyteller-key = { };
  services.storyteller = {
    enable = true;
    secretKeyFile = config.sops.secrets.storyteller-key.path;
    dataDir = "/media/media2/storyteller";
    whisperVariant = "linux-x64-cuda-12.9.0";
    cudaSupport = true;
    # GTX 1060 requires CUDA 12 for CTC inference.
    ctcCudaVersion = "12";
    settings = {
      ctcDevice = "webgpu";
      ctcDtype = "fp32";
    };
    # whisperx = {
    #   enable = true;
    #   device = "cuda";
    # };
    environment = {
      STORYTELLER_LOG_LEVEL = "debug";
      ENABLE_WEB_READER = "true";
      AUTH_URL = "https://storyteller.${domain}";
    };
  };
  # systemd.services.actual-server = {
  #   wantedBy = [ "multi-user.target" ];
  #   after = [ "network.target" ];
  #   description = "Actual Server";
  #   environment = {
  #     USER_FILES = "/var/lib/actual-server/user";
  #     SERVER_FILES = "/var/lib/actual-server/server";
  #   };
  #   script = "${pkgs.actualServer}/bin/actual-server";
  # };

  # services.k3s = {
  #   enable = true;
  #   extraFlags = "--no-deploy traefik";
  # };

  services.gitea = {
    enable = true;
    settings.server.HTTP_PORT = 3002;
    settings.server.ROOT_URL = "https://gitea.${domain}";
  };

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

  containers.downloader = {
    ephemeral = true;
    autoStart = true;
    enableTun = true;
    config = import ../downloader/configuration.nix top {
      inherit pkgs config;
      servicesDir = "/media/personal/services";
    };
    privateNetwork = true;
    hostAddress = "10.1.0.1";
    localAddress = "10.1.0.2";
    bindMounts = {
      "/media/media" = {
        hostPath = "/media/media";
        isReadOnly = false;
      };
      "/media/media2" = {
        hostPath = "/media/media2";
        isReadOnly = false;
      };
      "/media/personal" = {
        hostPath = "/media/personal";
        isReadOnly = false;
      };
      "/media/games" = {
        hostPath = "/media/games";
        isReadOnly = false;
      };
      "/d" = {
        hostPath = "/d";
        isReadOnly = false;
      };
      "/f" = {
        hostPath = "/f";
        isReadOnly = false;
      };
      "/var/lib" = {
        hostPath = "/media/personal/services/downloader/var/lib";
        isReadOnly = false;
      };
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
                { url = "http://${containers.downloader.localAddress}:${toString port}/"; }
              ];
            }
          ) downloader-services)
          // (pkgs.lib.attrsets.mapAttrs' (
            name: port:
            pkgs.lib.attrsets.nameValuePair "hermes-${name}" {
              loadBalancer.servers = [
                { url = "http://${containers.hermes-agent.localAddress}:${toString port}/"; }
              ];
            }
          ) hermes-services)
          // (pkgs.lib.attrsets.mapAttrs' (
            name: port:
            pkgs.lib.attrsets.nameValuePair "tony-${name}" {
              loadBalancer.servers = [
                { url = "http://${containers.tony-agent.localAddress}:${toString port}/"; }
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
                proxyPass = "http://${containers.downloader.localAddress}:${toString port}";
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

  systemd.services.plex.unitConfig.RequiresMountsFor = [ "/media/personal/services" ];
  services.plex = {
    enable = true;
    openFirewall = true;
    dataDir = "/media/personal/services/plex";
    user = "root";
    group = "root";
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

  sops.secrets.paperless-adminpass = {
    owner = "paperless";
    group = "paperless";
  };

  services.paperless = {
    enable = true;
    dataDir = "/var/lib/paperless";
    mediaDir = "/media/personal/paperless/media";
    consumptionDir = "/media/personal/paperless/consume";
    passwordFile = config.sops.secrets.paperless-adminpass.path;
    settings.PAPERLESS_URL = "https://paperless.${domain}";
  };

  sops.secrets.photoprism-adminpass = { };

  services.photoprism = {
    enable = true;
    originalsPath = "/media/personal/photos";
    importPath = "/media/personal/photos/import";
    passwordFile = config.sops.secrets.photoprism-adminpass.path;
  };

  # Immich photo/video management. Uses the native NixOS module which manages
  # its own PostgreSQL + Redis. Binds to 127.0.0.1:2283; Traefik proxies
  # https://immich.${domain} to it (port registered in services.nix).
  services.immich = {
    enable = true;
    host = "127.0.0.1";
    port = dex-services.immich;
    mediaLocation = "/media/personal/immich";
    settings.server.externalDomain = "https://immich.${domain}";
    # Enable hardware transcoding via the NVIDIA GPU / render node if present.
    accelerationDevices = null;
  };

  sops.secrets.kavita-token = {
    owner = "kavita";
    group = "kavita";
    restartUnits = [ "kavita.service" ];
  };

  services.kavita = {
    enable = true;
    credentials.token_key = config.sops.secrets.kavita-token.path;
    settings = {
      Port = 6000;
      TokenKey = "@token_key@";
    };
  };

  services.grafana.settings.server = {
    domain = "${domain}";
    root_url = "https://grafana.${domain}";
  };

  sops.secrets.homepage-env = { };
  services.homepage-dashboard = {
    enable = true;
    listenPort = 3001;
    openFirewall = true;
    environmentFiles = [ config.sops.secrets.homepage-env.path ];
    allowedHosts = "homepage.${domain}";
    settings = {
      title = "Lipscombe Home";
      providers.openweathermap = "{{HOMEPAGE_VAR_OPENWEATHERMAP}}";
    };
    widgets = [
      {
        resources = {
          cpu = true;
          disk = "/";
          memory = true;
        };
      }
      {
        search = {
          provider = "duckduckgo";
          target = "_blank";
        };
      }
    ];
    services = [
      {
        "Media Mangement" = [
          {
            Seerr = {
              icon = "seerr.png";
              href = "https://seerr.${domain}";
              description = "Movie and TV requests";
            };
          }
          {
            Sonarr = {
              icon = "sonarr.png";
              href = "https://sonarr.${domain}";
              description = "TV Series management";
              widget = {
                type = "sonarr";
                url = "https://sonarr.${domain}";
                key = "{{HOMEPAGE_VAR_SONARR}}";
              };
            };
          }
          {
            Radarr = {
              icon = "radarr.png";
              href = "https://radarr.${domain}";
              description = "Movie management";
              widget = {
                type = "radarr";
                url = "https://radarr.${domain}";
                key = "{{HOMEPAGE_VAR_RADARR}}";
              };
            };
          }
          {
            Lidarr = {
              icon = "lidarr.png";
              href = "https://lidarr.${domain}";
              description = "Music management";
              widget = {
                type = "lidarr";
                url = "https://lidarr.${domain}";
                key = "{{HOMEPAGE_VAR_LIDARR}}";
              };
            };
          }
          {
            Audiobookshelf = {
              icon = "audiobookshelf.png";
              href = "https://audiobookshelf.${domain}";
              description = "Audiobook management";
              widget = {
                type = "audiobookshelf";
                url = "https://audiobookshelf.${domain}";
                key = "{{HOMEPAGE_VAR_AUDIOBOOKSHELF}}";
              };
            };
          }
        ];
      }
      {
        "Download Clients" = [
          {
            Qui = {
              icon = "qbittorrent.png";
              href = "https://qui.${domain}";
              description = "qBittorrent management";
            };
          }
          {
            qBittorrent = {
              icon = "qbittorrent.png";
              href = "https://qbittorrent.${domain}";
              description = "Torrent Client";
              widget = {
                type = "qbittorrent";
                url = "https://qbittorrent.${domain}";
                username = "{{HOMEPAGE_VAR_QBITTORRENT_USER}}";
                password = "{{HOMEPAGE_VAR_QBITTORRENT_PASS}}";
              };
            };
          }
          {
            Prowlarr = {
              icon = "prowlarr.png";
              href = "https://prowlarr.${domain}";
              description = "Torrent Proxy";
              widget = {
                type = "prowlarr";
                url = "https://prowlarr.${domain}";
                key = "{{HOMEPAGE_VAR_PROWLARR}}";
              };
            };
          }
        ];
      }
      {
        "Media Providers" = [
          {
            RomM = {
              icon = "romm.png";
              href = "https://romm.${domain}";
              description = "ROM library and browser emulation";
            };
          }
          {
            Plex = {
              icon = "plex.png";
              href = "https://plex.${domain}";
              description = "Media provider";
              widget = {
                type = "plex";
                url = "https://plex.${domain}";
                key = "{{HOMEPAGE_VAR_PLEX}}";
              };
            };
          }
        ];
      }
    ];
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
