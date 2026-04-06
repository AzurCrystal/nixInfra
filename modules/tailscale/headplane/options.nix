{ ... }:
{
  flake.modules.nixos.headplane =
    { lib, ... }:
    {
      options.local.headplane = with lib; {
        publicDomain = mkOption {
          type = types.nullOr types.str;
          default = null;
          description = "Optional public domain used to expose Headplane through the local reverse proxy.";
        };

        dnsProvider = mkOption {
          type = types.nullOr types.str;
          default = null;
          description = "Optional ACME DNS provider used when exposing Headplane publicly.";
        };

        cookieSecretFile = mkOption {
          type = types.nullOr types.path;
          default = null;
          description = "Secret file used for the Headplane server cookie secret.";
        };

        integrationPreAuthKeySecretFile = mkOption {
          type = types.nullOr types.path;
          default = null;
          description = "Secret file used for the Headplane integration agent pre-auth key.";
        };

        agent.enable = mkOption {
          type = types.bool;
          default = true;
          description = "Whether to enable the embedded Headplane integration agent.";
        };
      };
    };
}
