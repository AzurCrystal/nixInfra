{ ... }:
{
  flake.modules.nixos.headplane =
    { config, lib, ... }:
    let
      cfg = config.local.headplane;
    in
    {
      config = lib.mkMerge [
        (lib.mkIf (cfg.cookieSecretFile != null) {
          vaultix.secrets.headplaneServerCookieSecret = {
            file = cfg.cookieSecretFile;
            owner = "headscale";
            group = "headscale";
          };
        })
        (lib.mkIf (cfg.agent.enable && cfg.integrationPreAuthKeySecretFile != null) {
          vaultix.secrets.headplaneIntegrationAgentPreAuthkeyPath = {
            file = cfg.integrationPreAuthKeySecretFile;
            owner = "headscale";
            group = "headscale";
          };
        })
      ];
    };
}
