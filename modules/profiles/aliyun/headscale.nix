{ ... }:
{
  flake.modules.nixos.aliyun =
    { config, ... }:
    {
      local.headscale = {
        publicDomain = config.local.infra.tailscale.controlPlaneHost;
        derpSecretFile = ../../../private/secrets/aliyun/headscaleDerp.age;
        derpPublicIPv4 = config.local.infra.publicNodes.aliyun.ipv4;
      };
    };
}
