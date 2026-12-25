{
  flake.modules.nixos.pi-roam =
    {
      config,
      lib,
      pkgs,
      utils,
      ...
    }:
    let
      cfg = config.services.pi-roam;
    in
    {
      options.services.pi-roam = {
        enable = lib.mkEnableOption "the Pi Roam server";
        package = lib.mkPackageOption pkgs "pi-roam" { };
        user = lib.mkOption {
          type = lib.types.nonEmptyStr;
          description = "Existing user whose home and Pi Roam data the server uses.";
        };
        host = lib.mkOption {
          type = lib.types.enum [
            "127.0.0.1"
            "0.0.0.0"
          ];
          default = "127.0.0.1";
          description = "IPv4 address to bind Pi Roam to.";
        };
        port = lib.mkOption {
          type = lib.types.ints.between 1 65535;
          default = 8799;
          description = "TCP port for the Pi Roam server.";
        };
        publicHost = lib.mkOption {
          type = lib.types.nullOr lib.types.nonEmptyStr;
          default = null;
          example = "pi.example.com";
          description = "Hostname (with optional port) Pi Roam accepts from a TLS reverse proxy.";
        };
        openFirewall = lib.mkEnableOption "opening the Pi Roam port in the firewall";
      };

      config = lib.mkIf cfg.enable {
        environment.systemPackages = [ cfg.package ];
        networking.firewall.allowedTCPPorts = lib.mkIf cfg.openFirewall [ cfg.port ];

        systemd.services.pi-roam = {
          description = "Pi Roam server";
          wantedBy = [ "multi-user.target" ];
          after = [ "network.target" ];
          path = [
            config.system.path
            pkgs.nodejs_26
          ];
          serviceConfig = {
            User = cfg.user;
            WorkingDirectory = config.users.users.${cfg.user}.home;
            ExecStart = utils.escapeSystemdExecArgs (
              [
                (lib.getExe cfg.package)
                "server"
                "--host"
                cfg.host
                "--port"
                (toString cfg.port)
              ]
              ++ lib.optionals (cfg.publicHost != null) [
                "--public-host"
                cfg.publicHost
              ]
            );
            Restart = "on-failure";
            RestartSec = "5s";
          };
        };
      };
    };
}
