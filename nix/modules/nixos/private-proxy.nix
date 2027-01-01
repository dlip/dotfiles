{
  flake.modules.nixos.private-proxy =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      cfg = config.services.private-proxy;
      inherit (cfg) domain;
      names = builtins.attrNames cfg.services;
      hosts = map (name: "${name}.${domain}") names;
      authHost = "auth.${domain}";
      authBackend = "127.0.0.1:9091";
      state = "/var/lib/authelia-proxy";
      secrets = config.sops.secrets;
      authSecret = {
        owner = "authelia-proxy";
        restartUnits = [ "authelia-proxy.service" ];
      };
      vhost = extraConfig: {
        useACMEHost = domain;
        logFormat = null;
        inherit extraConfig;
      };
      protectedHost =
        name: service:
        let
          host = "${name}.${domain}";
          backend = "127.0.0.1:${toString service.port}";
          rewriteOrigin = service.backendOrigin != null;
        in
        lib.nameValuePair host (vhost ''
          route {
            # Backlog validates both headers against its own HTTP listener.
            # Validate the external origin before translating it for the backend.
            ${lib.optionalString rewriteOrigin ''
              @foreign {
                header Origin *
                not header Origin https://${host}
              }
              respond @foreign 403
            ''}
            request_header -Remote-*
            request_header -X-Forwarded-User
            request_header -X-Auth-Request-*
            forward_auth ${authBackend} {
              uri /api/authz/forward-auth
            }
            ${lib.optionalString rewriteOrigin ''
              @browser header Origin https://${host}
              request_header @browser Origin ${service.backendOrigin}
            ''}
            reverse_proxy ${backend} {
              ${lib.optionalString rewriteOrigin "header_up Host ${backend}"}
              header_up Cookie "private_proxy_session=[^;]*" "private_proxy_session="
            }
          }
        '');
    in
    {
      options.services.private-proxy = {
        enable = lib.mkEnableOption "private HTTPS services behind Authelia";
        domain = lib.mkOption { type = lib.types.str; };
        user = lib.mkOption { type = lib.types.nonEmptyStr; };
        services = lib.mkOption {
          default = { };
          type = lib.types.attrsOf (
            lib.types.submodule {
              options = {
                port = lib.mkOption { type = lib.types.port; };
                backendOrigin = lib.mkOption {
                  type = lib.types.nullOr lib.types.str;
                  default = null;
                  description = "Translate a validated same-origin browser request to the loopback HTTP origin.";
                };
              };
            }
          );
        };
      };

      config = lib.mkIf cfg.enable {
        assertions = [
          {
            assertion =
              names != [ ]
              && lib.all (
                name: name != "auth" && builtins.match "[a-z0-9]([a-z0-9-]*[a-z0-9])?" name != null
              ) names;
            message = "Private proxy services must use DNS labels. The auth label is reserved.";
          }
          {
            assertion = lib.all (
              s: s.backendOrigin == null || s.backendOrigin == "http://127.0.0.1:${toString s.port}"
            ) (lib.attrValues cfg.services);
            message = "backendOrigin must match the service's loopback URL.";
          }
        ];

        sops.secrets = {
          proxy-duckdns-token = { };
          proxy-users = authSecret;
          proxy-session = authSecret;
          proxy-storage = authSecret;
          proxy-jwt = authSecret;
        };

        security.acme = {
          acceptTerms = true;
          certs.${domain} = {
            domain = "*.${domain}";
            dnsProvider = "duckdns";
            dnsResolver = "1.1.1.1:53";
            credentialFiles.DUCKDNS_TOKEN_FILE = secrets.proxy-duckdns-token.path;
            group = "caddy";
            reloadServices = [ "caddy.service" ];
          };
        };
        networking.hosts."127.0.0.1" = [ authHost ] ++ hosts;

        services.caddy = {
          enable = true;
          enableReload = false;
          globalConfig = ''
            admin off
            auto_https off
            servers {
              protocols h1 h2
              strict_sni_host on
            }
          '';
          virtualHosts = {
            ${authHost} = vhost "reverse_proxy ${authBackend}";
          }
          // lib.mapAttrs' protectedHost cfg.services;
        };

        environment.systemPackages = [ pkgs.authelia ];
        services.authelia.instances.proxy = {
          enable = true;
          secrets = {
            jwtSecretFile = secrets.proxy-jwt.path;
            sessionSecretFile = secrets.proxy-session.path;
            storageEncryptionKeyFile = secrets.proxy-storage.path;
          };
          settings = {
            server.address = "tcp://${authBackend}/";
            log.level = "info";
            authentication_backend = {
              file.path = secrets.proxy-users.path;
              password_change.disable = true;
              password_reset.disable = true;
            };
            access_control = {
              default_policy = "deny";
              rules = [
                {
                  domain = hosts;
                  subject = [ "user:${cfg.user}" ];
                  policy = "two_factor";
                }
              ];
            };
            default_2fa_method = "totp";
            totp.issuer = domain;
            webauthn.disable = true;
            regulation = {
              max_retries = 5;
              find_time = "2m";
              ban_time = "10m";
            };
            session = {
              name = "private_proxy_session";
              same_site = "lax";
              cookies = [
                {
                  inherit domain;
                  authelia_url = "https://${authHost}";
                }
              ];
            };
            storage.local.path = "${state}/db.sqlite3";
            notifier.filesystem.filename = "${state}/notifications.txt";
          };
        };
      };
    };
}
