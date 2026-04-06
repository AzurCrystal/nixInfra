{ ... }:
{
  flake.modules.nixos.mcpMemoryService =
    { lib, ... }:
    {
      options.local.services.mcpMemoryService.nginx = with lib; mkOption {
        default = { };
        description = "Optional nginx reverse proxy and ACME integration for the HTTP interface.";
        type = types.submodule {
          options = {
            enable = mkEnableOption "nginx reverse proxy for mcp-memory-service";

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
              description = "Optional DNS provider for ACME DNS-01 challenges.";
            };
          };
        };
      };
    };
}
