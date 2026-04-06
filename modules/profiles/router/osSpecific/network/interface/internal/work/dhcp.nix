{ ... }:
{
  flake.modules.nixos.router =
    { config, ... }:
    let
      net = config.local.infra.routerAddrs.work;
      devices = config.local.infra.routerDevices;
    in
    {
      services.kea.dhcp4 = {
        settings = {
          interfaces-config = {
            interfaces = [
              "work/${net.gatewayV4}"
            ];
          };
          subnet4 = [
            {
              # Work Interface
              id = 2;
              subnet = net.subnetV4;
              interface = "work";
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
              reservations-global = false;
              reservations-in-subnet = true;
              reservations-out-of-pool = true;
              reservations = [
                {
                  hw-address = devices.workReservationMac;
                  ip-address = net.reservationV4;
                }
              ];
            }
          ];
        };
      };
    };
}
