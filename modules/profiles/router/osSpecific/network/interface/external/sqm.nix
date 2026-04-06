{ ... }:
{
  flake.modules.nixos.router =
    { pkgs, ... }:

    {
      boot.kernel.sysctl = {
        "net.core.default_qdisc" = "cake";
      };
      systemd.network = {
        networks."50-ppp0" = {
          cakeConfig = {
            Bandwidth = "105M";
            RTTSec = "50ms";
          };
        };
        netdevs."00-ifb4ppp0".netdevConfig = {
          Kind = "ifb";
          Name = "ifb4ppp0";
        };
        networks."10-ifb4ppp0" = {
          name = "ifb4ppp0";
          networkConfig.LinkLocalAddressing = "no";
          linkConfig.RequiredForOnline = false;
          cakeConfig = {
            Bandwidth = "1100M";
            OverheadBytes = 50; # 35 是典型的PON网络开销, 38 是典型的以太网开销, 当前实践可能不应低于 50
            RTTSec = "50ms";
          };
        };
      };
      services.networkd-dispatcher.rules."10-tc" = {
        onState = [ "routable" ]; # or configured
        script = ''
          #!${pkgs.runtimeShell}
          if [[ $IFACE == "ppp0" ]] && ! ${pkgs.iproute2}/bin/tc filter show dev ppp0 ingress | grep -q "mirred"; then
            # Add parent qdisc if not loaded yet
            if ! tc qdisc show dev ppp0 | grep -q "clsact"; then
              ${pkgs.iproute2}/bin/tc qdisc add dev ppp0 clsact
            fi
            ${pkgs.iproute2}/bin/tc filter add dev ppp0 ingress matchall action mirred egress redirect dev ifb4ppp0
          fi
        '';
      };
    };

}
