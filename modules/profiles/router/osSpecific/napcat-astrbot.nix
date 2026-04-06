{ ... }:
{
  flake.modules.nixos.router =
    { config, ... }:
    let
      domain = config.local.infra.primaryDomain;
    in
    {
      vaultix.secrets.shipyard-token = {
        file = ../../../../private/secrets/router/shipyard-token.age;
      };

      local.napcatAstrbot = {
        enable = true;
        nginx = {
          enable = true;
          domain = {
            astrbot = "astrbot.${domain}";
            napcat = "napcat.${domain}";
          };
        };
        shipyard = {
          enable = true;
          tokenFile = config.vaultix.secrets.shipyard-token.path;
        };
      };
    };
}
