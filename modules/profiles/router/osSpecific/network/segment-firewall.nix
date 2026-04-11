{ ... }:
let
  einatInternalIfNames = [
    "manager"
    "main"
    "work"
    "iot"
    "guest"
  ];

  lanServiceIfNames = [
    "manager"
    "main"
    "work"
    "iot"
  ];

  lanServiceTcpPorts = [
    53
    80
    443
    5432
    9154
    25565
  ];

  lanServiceUdpPorts = [
    53
    443
  ];

  ts0ServiceTcpPorts = [
    25565
  ];

  ts0ServiceUdpPorts = [ ];

  einatPortSet = ''{ 20000-25564, 25566-60999 }'';
in
{
  flake.modules.nixos.router =
    { lib, ... }:
    {
      networking = {
        firewall = {
          enable = true;
          # Router-local services are only reachable from explicitly chosen LAN segments.
          # Do not use global allowed*Ports here, otherwise ppp0 would inherit them too.
          interfaces =
            lib.genAttrs lanServiceIfNames (_: {
              allowedUDPPorts = lanServiceUdpPorts;
              allowedTCPPorts = lanServiceTcpPorts;
            })
            // {
              # Tailnet traffic is separately authorized by headscale ACLs, but the router
              # still keeps a local port whitelist instead of treating ts0 as fully trusted.
              ts0 = {
                allowedUDPPorts = ts0ServiceUdpPorts;
                allowedTCPPorts = ts0ServiceTcpPorts;
              };
            };
        };

        nftables = {
          enable = true;
          tables = {
            vlan_policy = {
              enable = true;
              family = "inet";
              content = ''
                chain input {
                  type filter hook input priority -10; policy accept;
                  ct state established,related accept
                  # The ppp0 pre-filter runs before the regular firewall input chain, so
                  # allow the IPv6 uplink control-plane packets that networkd/DHCPv6 need
                  # before enforcing the blanket WAN drop for router-local services.
                  iifname "ppp0" icmpv6 type != { nd-redirect, 139 } accept
                  iifname "ppp0" ip6 daddr fe80::/64 udp dport 546 accept
                  # ppp0 is a pure WAN boundary here: no router-local service should be reachable
                  # from PPPoE unless this file explicitly allows it in the future.
                  iifname "ppp0" drop
                }

                chain forward {
                  type filter hook forward priority filter; policy drop;
                  ct state established,related accept
                  # einat does Endpoint-Independent filtering outside netfilter conntrack,
                  # so IPv4 inbound packets for active NAT44 mappings must be allowed explicitly.
                  # Keep this IPv4-only, otherwise delegated IPv6 hosts would inherit a broad
                  # WAN ingress exception on the same port ranges.
                  meta nfproto ipv4 iifname "ppp0" oifname { ${builtins.concatStringsSep ", " (map (name: "\"${name}\"") einatInternalIfNames)} } tcp dport ${einatPortSet} accept
                  meta nfproto ipv4 iifname "ppp0" oifname { ${builtins.concatStringsSep ", " (map (name: "\"${name}\"") einatInternalIfNames)} } udp dport ${einatPortSet} accept
                  iifname "manager" oifname "manager" accept
                  iifname "main" oifname "main" accept
                  iifname "work" oifname "work" accept
                  iifname "iot" oifname "iot" accept
                  iifname "manager" oifname { "main", "work", "iot" } accept
                  iifname "main" oifname "iot" accept
                  iifname { "manager", "main", "work", "iot", "guest" } oifname "wan" accept
                  iifname { "manager", "main", "work", "iot", "guest" } oifname "ppp0" accept
                  iifname "guest" drop
                }
              '';
            };
          };
        };
      };

    };
}
