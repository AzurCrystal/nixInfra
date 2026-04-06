{ ... }:
{
  flake.modules.nixos.vaultwarden =
    {
      config,
      lib,
      ...
    }:
    let
      cfg = config.local.vaultwarden;
    in
    {
      options.local.vaultwarden = with lib; {
        publicDomain = mkOption {
          type = types.nullOr types.str;
          default = null;
          description = "Optional public domain used to expose Vaultwarden through the local reverse proxy.";
        };

        dnsProvider = mkOption {
          type = types.nullOr types.str;
          default = null;
          description = "Optional ACME DNS provider used when exposing Vaultwarden publicly.";
        };

        environmentSecretFile = mkOption {
          type = types.nullOr types.path;
          default = null;
          description = "Optional Vaultix secret file used as Vaultwarden's environment file.";
        };
      };

      config = lib.mkMerge [
        {
          services.vaultwarden = {
            enable = true;
            dbBackend = "postgresql";
            # dbbackend config in specific profile
          };
        }
        (lib.mkIf (cfg.environmentSecretFile != null) {
          vaultix.secrets.vaultwarden.file = cfg.environmentSecretFile;
          services.vaultwarden.environmentFile = config.vaultix.secrets.vaultwarden.path;
        })
        (lib.mkIf (cfg.publicDomain != null) {
          local.reverseProxy.virtualHosts.vaultwarden = {
            domain = cfg.publicDomain;
            dnsProvider = cfg.dnsProvider;
            locations."/" = {
              proxyPass = "http://localhost:8080";
              proxyWebsockets = true;
              recommendedProxySettings = true;
            };
          };
        })
      ];
    };
}
