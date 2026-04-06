{ ... }:
{
  flake.modules.nixos.newApi =
    { lib, ... }:
    {
      options.local.services.newApi.nginx = with lib; mkOption {
        default = { };
        description = "Optional nginx reverse proxy and ACME integration for New API.";
        type = types.submodule {
          options = {
            enable = mkEnableOption "nginx reverse proxy for New API";

            domain = mkOption {
              type = types.nullOr types.str;
              default = null;
              description = "Primary domain name exposed by nginx.";
            };

            serverAliases = mkOption {
              type = types.listOf types.str;
              default = [ ];
              description = "Additional server aliases for the nginx virtual host.";
            };

            dnsProvider = mkOption {
              type = types.nullOr types.str;
              default = null;
              description = ''
                Optional dns provider set on `security.acme.certs`.
                Leave null to rely on `security.acme.defaults`.
              '';
            };
          };
        };
      };
    };
}
