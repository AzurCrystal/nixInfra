{
  flake.modules.nixos.headscale =
    {
      config,
      lib,
      ...
    }:
    let
      cfg = config.local.headscale;
    in
    {
      config = lib.mkIf (cfg.derpSecretFile != null) {
        vaultix.secrets.headscaleDerp = {
          file = cfg.derpSecretFile;
          name = "derp.yaml";
          owner = config.services.headscale.user;
          group = config.services.headscale.group;
        };
      };
    };
}
