{ ... }:
{
  flake.modules.nixos.aliyun =
    { ... }:
    {
      local.tailscale = {
        authKeySecretFile = ../../../private/secrets/aliyun/tailscaleAuthkey.age;
        useRoutingFeatures = "both";
        acceptRoutes = false;
        acceptDns = false;
      };
    };
}
