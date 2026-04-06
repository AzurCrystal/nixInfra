{ ... }:
{
  flake.modules.nixos.router =
    {
      config,
      ...
    }:
    let
      net = config.local.infra.routerAddrs.main;
    in
    {

      systemd.network = {
        netdevs."20-main" = {
          netdevConfig = {
            Kind = "vlan";
            Name = "main";
          };
          vlanConfig.Id = 20;
        };

        networks."50-main" = {
          matchConfig.Name = "main";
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
            EmitDomains = false;
          };
        };
      };
    };
}
