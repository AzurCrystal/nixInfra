{
  flake.modules.nixos.lightrag =
    { lib, ... }:
    {
      options.local.services.lightrag.nginx = with lib; mkOption {
        default = { };
        description = "Optional nginx reverse proxy and ACME integration for LightRAG.";
        type = types.submodule {
          options = {
            enable = mkEnableOption "nginx reverse proxy for LightRAG";

            domain = mkOption {
              type = types.nullOr types.str;
              default = null;
              description = "Primary domain exposed by the nginx virtual host.";
            };

            serverAliases = mkOption {
              type = types.listOf types.str;
              default = [ ];
              description = "Additional server aliases for the LightRAG nginx virtual host.";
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
