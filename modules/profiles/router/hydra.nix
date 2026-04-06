{ ... }:
{
  flake.modules.nixos.router =
    { config, ... }:
    {
      local.hydra = {
        publicDomain = "hydra.${config.local.infra.primaryDomain}";
      };
    };
}
