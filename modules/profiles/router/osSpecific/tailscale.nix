{ ... }:
{
  flake.modules.nixos.router =
    { config, ... }:
    {
      local.tailscale = {
        authKeySecretFile = ../../../../private/secrets/router/tailscale/authkey.age;
        useRoutingFeatures = "both";
        acceptRoutes = true;
        acceptDns = false;
        advertiseRoutes = [
          config.local.infra.routerAddrs.lanSupernetV4
        ];
      };
    };
}
