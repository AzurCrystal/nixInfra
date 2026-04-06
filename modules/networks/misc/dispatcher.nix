{
  flake.modules.nixos.network-dispatcher =
    { pkgs, ... }:
    {
      services.networkd-dispatcher = {
        enable = true;
        rules = {
          "50-offload" = {
            onState = [
              "routable"
              "carrier"
            ];
            # https://www.kernel.org/doc/html/latest/networking/segmentation-offloads.html
            # https://tailscale.com/kb/1319/performance-best-practices#ethtool-configuration
            # https://tailscale.com/blog/more-throughput
            # https://lore.kernel.org/netdev/89c19324a093536f1e0e2e3de3a36df4207a28d3.camel@redhat.com
            # https://lore.kernel.org/netdev/20220203015139.3022854-15-eric.dumazet@gmail.com
            script = ''
              #!${pkgs.runtimeShell}
              ${pkgs.ethtool}/bin/ethtool -K "$IFACE" tx-udp-segmentation on rx-udp-gro-forwarding on rx-gro-list off 2>/dev/null || true
              ${pkgs.iproute2}/bin/ip link set dev "$IFACE" gso_max_size 524280 gro_max_size 524280 2>/dev/null || true
              ${pkgs.iproute2}/bin/ip link set dev "$IFACE" gso_ipv4_max_size 524280 gro_ipv4_max_size 524280 2>/dev/null || true
            '';
          };
        };
      };
    };
}
