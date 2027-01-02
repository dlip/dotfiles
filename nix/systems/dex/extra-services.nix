top@{ self, ... }:
{ domain }:
{
  config,
  lib,
  pkgs,
  ...
}:
let
  dex-services = import ./services.nix;
in
{
  imports = [
    self.modules.nixos.komf
    self.inputs.tududi.nixosModules.default
    self.inputs.sparkyfitness.nixosModules.sparkyfitness
    self.inputs.hermes-agent.nixosModules.default
    self.inputs.storyteller.nixosModules.default
  ];

  options.dex.extraServices.enable = lib.mkEnableOption "DEX media, home automation, cameras, personal apps, AI agents and downloader";

  config = lib.mkIf config.dex.extraServices.enable {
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
                provider = "openai-codex";
                default = "gpt-6.3-astra";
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

    sops.secrets.romm-env = {
      restartUnits = [
        "romm.service"
        "romm-worker.service"
        "romm-scan-worker.service"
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
        self.inputs.sparkyfitness.packages.${pkgs.stdenv.hostPlatform.system}.sparkyfitness-server.overrideAttrs (old: {
          doCheck = false;
          # pnpmDeps = old.pnpmDeps.overrideAttrs {
          #   outputHash = "sha256-X4rEfgxFWYkFvbR723oV2RMA+L6JOTIfhQtsPd6Eh8U=";
          # };
        })
      );
      frontendPackage = lib.mkForce (
        self.inputs.sparkyfitness.packages.${pkgs.stdenv.hostPlatform.system}.sparkyfitness-frontend.overrideAttrs (_: {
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

    services.gitea = {
      enable = true;
      settings.server.HTTP_PORT = 3002;
      settings.server.ROOT_URL = "https://gitea.${domain}";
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

    systemd.services.plex.unitConfig.RequiresMountsFor = [ "/media/personal/services" ];
    services.plex = {
      enable = true;
      openFirewall = true;
      dataDir = "/media/personal/services/plex";
      user = "root";
      group = "root";
    };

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
  };
}
