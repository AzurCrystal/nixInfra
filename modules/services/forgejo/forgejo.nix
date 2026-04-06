{ ... }:
{
  flake.modules.nixos.forgejo =
    {
      lib,
      config,
      ...
    }:
    let
      cfg = config.local.forgejo;
      srv = config.services.forgejo.settings.server;
    in
    {
      options = {
        services.forgejo.settings.DEFAULT.APP_NAME = lib.mkOption {
          type = lib.types.str;
          default = "Forgejo";
          description = "Compatibility declaration for the upstream appName rename target.";
        };

        local.forgejo = with lib; {
          publicDomain = mkOption {
            type = types.nullOr types.str;
            default = null;
            description = "Optional public domain used to expose Forgejo through the local reverse proxy.";
          };

          dnsProvider = mkOption {
            type = types.nullOr types.str;
            default = null;
            description = "Optional ACME DNS provider used when exposing Forgejo publicly.";
          };

          clientMaxBodySize = mkOption {
            type = types.str;
            default = "1G";
            description = "Client max body size applied to the generated Forgejo reverse proxy host.";
          };

          admin = {
            enable = mkEnableOption "Forgejo admin bootstrapping";

            username = mkOption {
              type = types.str;
              default = "AzurCrystal";
              description = "Forgejo admin username used during bootstrap.";
            };

            email = mkOption {
              type = types.str;
              default = config.local.identity.email;
              description = "Forgejo admin email used during bootstrap.";
            };

            passwordSecretFile = mkOption {
              type = types.nullOr types.path;
              default = null;
              description = "Optional Vaultix secret file containing the Forgejo admin password.";
            };
          };
        };
      };

      config = lib.mkMerge [
        {
          assertions = [
            {
              assertion = !cfg.admin.enable || cfg.admin.passwordSecretFile != null;
              message = "local.forgejo.admin.enable=true requires local.forgejo.admin.passwordSecretFile to be set.";
            }
          ];

          services.forgejo = {
            enable = true;
            database = {
              type = "postgres";
            };
            lfs.enable = true;
            settings = {
              server = {
                SSH_PORT = lib.head config.services.openssh.ports;
                PROTOCOL = "http+unix";
              };
              service.DISABLE_REGISTRATION = true;
              actions = {
                ENABLED = true;
                DEFAULT_ACTIONS_URL = "github";
              };
              mailer.ENABLED = false;
            };
          };

          preservation.preserveAt = {
            "/nix/persistence" = {
              directories = [
                "/var/lib/forgejo"
              ];
            };
          };
        }
        (lib.mkIf (cfg.publicDomain != null) {
          services.forgejo.settings.server = {
            DOMAIN = cfg.publicDomain;
            ROOT_URL = "https://${cfg.publicDomain}";
          };

          local.reverseProxy.virtualHosts.forgejo = {
            domain = cfg.publicDomain;
            dnsProvider = cfg.dnsProvider;
            extraConfig = ''
              client_max_body_size ${cfg.clientMaxBodySize};
            '';
            locations."/" = {
              proxyPass = "http://unix:${srv.HTTP_ADDR}";
              recommendedProxySettings = true;
            };
          };
        })
        (lib.mkIf (cfg.admin.enable && cfg.admin.passwordSecretFile != null) {
          vaultix.secrets.forgejo-admin-password = {
            file = cfg.admin.passwordSecretFile;
            owner = "forgejo";
          };

          systemd.services.forgejo.preStart =
            let
              adminCmd = "${lib.getExe config.services.forgejo.package} admin user";
              pwd = config.vaultix.secrets.forgejo-admin-password;
            in
            ''
              ${adminCmd} create --admin --email ${lib.escapeShellArg cfg.admin.email} --username ${lib.escapeShellArg cfg.admin.username} --password "$(tr -d '\n' < ${pwd.path})" || true
              ## uncomment this line to change an admin user which was already created
              # ${adminCmd} change-password --username ${lib.escapeShellArg cfg.admin.username} --password "$(tr -d '\n' < ${pwd.path})" || true
            '';
        })
      ];
    };
}
