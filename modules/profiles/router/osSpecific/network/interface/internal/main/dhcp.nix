{ ... }:
{
  flake.modules.nixos.router =
    { config, ... }:
    let
      net = config.local.infra.routerAddrs.main;
    in
    {
      services.kea.dhcp4 = {
        settings = {
          interfaces-config = {
            interfaces = [
              "main/${net.gatewayV4}"
            ];
          };
          subnet4 = [
            {
              # Main Interface
              id = 3;
              subnet = net.subnetV4;
              interface = "main";
              pools = [
                {
                  pool = net.poolV4;
                }
              ];
              option-data = [
                {
                  name = "routers";
                  code = 3;
                  data = net.gatewayV4;
                }
                {
                  name = "domain-name-servers";
                  code = 6;
                  data = net.gatewayV4;
                }
                {
                  name = "ntp-servers";
                  code = 42;
                  data = net.gatewayV4;
                }
              ];
              #reservations-global = false;
              #reservations-in-subnet = true;
              #reservations-out-of-pool = true;
            }
          ];
        };
      };
    };
}
