{ ... }:
{
  flake.modules.nixos.aliyun =
    { config, ... }:
    {
      local.services.planarally = {
        enable = true;
        nginx = {
          enable = true;
          domain = config.local.infra.publicServices.planarallyHost;
        };
      };
    };
}
