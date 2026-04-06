{ ... }:
{
  flake.modules.nixos.router =
    {
      config,
      ...
    }:
    let
      net = config.local.infra.routerAddrs.work;
    in
    {

      systemd.network = {
        netdevs."20-work" = {
          netdevConfig = {
            Kind = "vlan";
            Name = "work";
          };
          vlanConfig.Id = 10;
        };

        networks."50-work" = {
          matchConfig.Name = "work";
          address = [
            net.gatewayV4Cidr
            "fe80::1/64"
          ];
          linkConfig.RequiredForOnline = "routable";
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
        };
      };
    };
}
