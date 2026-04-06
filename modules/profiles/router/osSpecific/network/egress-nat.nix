{ inputs, ... }:
let
  internalIfNames = [
    "lo"
    "manager"
    "main"
    "work"
    "guest"
    "iot"
  ];

  # Keep the router's own public service ports outside the Full Cone NAT pool.
  einatPortRanges = [
    "20000-25564"
    "25566-60999"
  ];
in
{
  flake.modules.nixos.router =
    { config, ... }:
    {
      imports = with inputs.self.modules.nixos; [
        nat
      ];

      networking.nat.enable = false;

      services.einat = {
        enable = true;
        config = {
          defaults = rec {
            tcp_ranges = einatPortRanges;
            udp_ranges = tcp_ranges;
          };
          interfaces = [
            {
              if_name = "ppp0";
              nat44 = true;
              snat_internals = [
                config.local.infra.routerAddrs.lanSupernetV4
              ];
              ipv4_hairpin_route.internal_if_names = internalIfNames;
            }
          ];
        };
      };

      systemd.services.einat = {
        after = [
          "network-online.target"
          "pppd-unicom.service"
          "sys-subsystem-net-devices-ppp0.device"
        ];
        wants = [
          "network-online.target"
          "pppd-unicom.service"
          "sys-subsystem-net-devices-ppp0.device"
        ];
      };
    };
}
