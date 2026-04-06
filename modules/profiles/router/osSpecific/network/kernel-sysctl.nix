{
  flake.modules.nixos.router =
    { ... }:
    {
      boot.kernelParams = [
        "default_hugepagesz=2M"
        "hugepagesz=2M"
        "hugepages=17000"
        "transparent_hugepage=madvise"
      ];

      boot.kernel.sysctl = {
        # ============ IP 转发 ============
        "net.ipv4.ip_forward" = 1;
        "net.ipv4.conf.all.forwarding" = true;
        "net.ipv6.conf.all.forwarding" = true;

        # ============ IPv6 配置 ============
        "net.ipv6.conf.all.accept_ra" = 0;
        "net.ipv6.conf.all.autoconf" = 0;
        "net.ipv6.conf.all.use_tempaddr" = 0;

        # ============ 缓冲区优化（针对 2.5GbE + 64GB 内存）============
        "net.core.rmem_max" = 33554432; # 32MB（原 25MB）
        "net.core.wmem_max" = 16777216; # 16MB（原 640KB）⚠️ 关键提升
        "net.ipv4.tcp_rmem" = "4096 131072 33554432"; # min/default/max
        "net.ipv4.tcp_wmem" = "4096 131072 16777216";

        # ============ 队列和 Backlog（利用 8C/16T CPU）============
        "net.core.netdev_max_backlog" = 32768; # 网络设备队列（默认 1000）
        "net.core.somaxconn" = 8192; # Socket 监听队列（默认 128）
        "net.ipv4.tcp_max_syn_backlog" = 16384; # SYN 队列（默认 1024）

        # ============ TCP 性能优化 ============
        "net.ipv4.tcp_fastopen" = 3;
        "net.ipv4.tcp_congestion_control" = "bbr";
        "net.ipv4.tcp_window_scaling" = 1; # 启用窗口缩放
        "net.ipv4.tcp_timestamps" = 1; # 启用时间戳
        "net.ipv4.tcp_slow_start_after_idle" = 0; # 禁用空闲后慢启动
        "net.ipv4.tcp_mtu_probing" = 1; # 启用 MTU 探测

        # ============ TCP Keep-Alive ============
        "net.ipv4.tcp_keepalive_time" = 600; # 10 分钟（默认 7200s）
        "net.ipv4.tcp_keepalive_intvl" = 30; # 探测间隔 30s
        "net.ipv4.tcp_keepalive_probes" = 3; # 探测次数 3 次

        # ============ Conntrack 扩容（64GB 内存无压力）============
        "net.netfilter.nf_conntrack_acct" = true;
        "net.netfilter.nf_conntrack_timestamp" = true;
        "net.netfilter.nf_conntrack_max" = 524288; # 52 万（原 26 万）
        "net.netfilter.nf_conntrack_buckets" = 131072; # 桶数 = max/4

        # ============ Conntrack 超时优化 ============
        "net.netfilter.nf_conntrack_tcp_timeout_established" = 21600; # 6 小时（保持长连接）
        "net.netfilter.nf_conntrack_tcp_timeout_syn_sent" = 60; # SYN 发送
        "net.netfilter.nf_conntrack_tcp_timeout_syn_recv" = 30; # SYN 接收
        "net.netfilter.nf_conntrack_tcp_timeout_fin_wait" = 60; # FIN 等待
        "net.netfilter.nf_conntrack_tcp_timeout_time_wait" = 60; # TIME_WAIT
        "net.netfilter.nf_conntrack_tcp_timeout_close_wait" = 30; # CLOSE_WAIT
        "net.netfilter.nf_conntrack_udp_timeout" = 60;
        "net.netfilter.nf_conntrack_udp_timeout_stream" = 180;
        "net.netfilter.nf_conntrack_icmp_timeout" = 10; # ICMP
        "net.netfilter.nf_conntrack_generic_timeout" = 60; # 通用协议

        # ============ 内存管理（64GB 内存）============
        "net.ipv4.tcp_mem" = "1572864 2097152 3145728"; # 6GB/8GB/12GB（页）
        "net.ipv4.ipfrag_high_thresh" = 8388608; # 8MB
        "net.ipv4.ipfrag_low_thresh" = 6291456; # 6MB
      };
    };
}
