{ ... }:
{
  flake.modules.nixos.router =
    {
      config,
      ...
    }:
    let
      net = config.local.infra.routerAddrs.manager;
    in
    {

      systemd.network = {
        netdevs."20-manager" = {
          netdevConfig = {
            Kind = "vlan";
            Name = "manager";
          };
          vlanConfig.Id = 2;
        };

        networks."50-manager" = {
          matchConfig.Name = "manager";
          address = [
            net.gatewayV4Cidr
            "fe80::1/64"
          ];
          networkConfig = {
            DHCPPrefixDelegation = true;
            IPv6SendRA = true;
            IPv6AcceptRA = false;
          };
          ipv6SendRAConfig = {
            RouterLifetimeSec = 1800;
            EmitDNS = true;
            DNS = "fe80::1";
            Managed = true;
            OtherInformation = true;
          };
          linkConfig.RequiredForOnline = "routable";
        };
      };

    };
}
