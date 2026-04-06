{ ... }:
{
  flake.modules.nixos.aiStack =
    {
      lib,
      config,
      ...
    }:
    let
      cfg = config.local.aiStack;
      domain = config.local.infra.primaryDomain;
    in
    {
      config = lib.mkIf cfg.enable {
        local.services.newApi = {
          enable = true;
          port = 8086;
          user = "newapi";
          group = "newapi";
          serverAddress = "https://api.${domain}";
          environmentFile = config.vaultix.secrets."new-api".path;
          database.backend = "postgresql";
          postgres = {
            host = "/run/postgresql";
            user = "newapi";
            database = "newapi";
          };
          nginx = {
            enable = true;
            domain = "api.${domain}";
          };
        };
      };
    };
}
