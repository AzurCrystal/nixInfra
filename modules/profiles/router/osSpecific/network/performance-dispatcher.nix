# Router 网络优化配置（Intel I226-V 2.5GbE + Bond 架构）
# 极致性能模式：Ring Buffer 4096 + 中断合并 50μs + RPS/RFS
{
  flake.modules.nixos.router =
    { pkgs, ... }:
    {
      services.networkd-dispatcher.rules = {
        # ============ Ring Buffer + 中断合并（路由器专用）============
        "55-router-ring-buffer" = {
          onState = [
            "routable"
            "carrier"
          ];
          script = ''
            #!${pkgs.runtimeShell}

            # Ring Buffer 优化（Intel I226-V 最大 4096）
            # 注意：仅应用于物理接口（eth0/eth1），Bond 和 VLAN 接口会自动继承
            case "$IFACE" in
              eno*|enp*)
                echo "[Router] Optimizing Ring Buffer for $IFACE (physical interface)"
                ${pkgs.ethtool}/bin/ethtool -G "$IFACE" rx 4096 tx 4096 2>/dev/null || true

                # 中断合并（极致性能：50μs）
                # Intel I226-V (igc) 使用 Queue Pair 模式，rx-usecs 同时控制 Rx 和 Tx
                echo "[Router] Setting interrupt coalescing to 50μs for $IFACE"
                ${pkgs.ethtool}/bin/ethtool -C "$IFACE" rx-usecs 50 2>/dev/null || true
                ;;
              *)
                # Bond、VLAN 等虚拟接口跳过 ethtool 配置
                ;;
            esac
          '';
        };

        # ============ 多队列 RPS/RFS 配置（针对 Bond + VLAN 架构）============
        "60-router-multiqueue" = {
          onState = [ "routable" ];
          script = ''
            #!${pkgs.runtimeShell}

            # 仅对物理接口和 Bond 接口启用 RPS/RFS
            case "$IFACE" in
              eno*|enp*|bond*)
                echo "[Router] Enabling RPS/RFS for $IFACE"

                # RPS（接收包分流）- 使用所有 8 个 CPU 核心
                for rx in "/sys/class/net/$IFACE/queues/rx-"*/rps_cpus; do
                  [ -f "$rx" ] && echo "ff" > "$rx"  # ff = 11111111 (8 核)
                done

                # RFS（接收流分流）- 每个队列 32768 条目
                for rx in "/sys/class/net/$IFACE/queues/rx-"*/rps_flow_cnt; do
                  [ -f "$rx" ] && echo 32768 > "$rx"
                done
                ;;
              *)
                # VLAN 接口不需要单独配置 RPS/RFS
                ;;
            esac
          '';
        };

        # ============ 全局 RPS 配置（系统级）============
        "70-router-rps-global" = {
          onState = [ "routable" ];
          script = ''
            #!${pkgs.runtimeShell}

            # 仅在主接口 up 时设置一次全局 RPS 参数
            if [ "$IFACE" = "bond0" ] || [ "$IFACE" = "enp2s0" ] || [ "$IFACE" = "eno1" ]; then
              echo "[Router] Setting global RPS parameters"

              # 全局 RFS 条目总数（推荐：队列数 × 每队列条目数）
              # Intel I226-V: 4 队列 × 2 网卡 × 32768 = 262144
              [ -f /proc/sys/net/core/rps_sock_flow_entries ] && \
                echo 262144 > /proc/sys/net/core/rps_sock_flow_entries
            fi
          '';
        };
      };
    };
}
