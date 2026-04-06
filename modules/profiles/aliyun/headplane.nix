{ ... }:
{
  flake.modules.nixos.aliyun =
    { config, ... }:
    {
      local.headplane = {
        publicDomain = config.local.infra.publicServices.headplaneHost;
        cookieSecretFile = ../../../private/secrets/aliyun/headplaneServerCookie.age;
        agent.enable = false;
      };
    };
}
