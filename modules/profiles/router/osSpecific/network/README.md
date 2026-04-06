# Router 网络边界层索引

这个目录描述的是 `router` 这台机器最核心的家庭网络边界层。

它不是一个抽象的、可复用的网络模块集合，而是一个和当前硬件、接线方式、上游网络、内网分段策略强绑定的拓扑实现。
阅读和修改它时，优先目标不是“提炼通用模式”，而是：

- 快速看清现在的真实拓扑
- 减少误改网络边界层时的认知负担
- 保持职责边界清晰

## 一眼看懂当前拓扑

### 物理与二层骨架

- `eth0` 和 `eth1` 通过 MAC 地址绑定到物理网卡。
- 两张物理口聚合为 `bond0`，模式是 `802.3ad`。
- `bond0` 再承载所有 VLAN。
- 当前 VLAN 划分为：
  - `manager` = VLAN 2
  - `work` = VLAN 10
  - `main` = VLAN 20
  - `guest` = VLAN 80
  - `iot` = VLAN 90
  - `wan` = VLAN 100

### 上游与出口

- `wan` 是物理上联 VLAN，静态地址见 `local.infra.routerAddrs.wan.uplinkV4Cidr`。
- 真正出公网的逻辑出口是 `ppp0`。
- `ppp0` 通过 PPPoE 在 `wan` 上拨号。
- IPv4 默认路由和 IPv6 默认路由都落在 `ppp0`。
- IPv6 前缀委派也通过 `ppp0` 获取，再向各内网段继续分发。

### 内网分段

| 网段 | VLAN | 网关地址 | 主要用途 |
| --- | --- | --- | --- |
| `manager` | 2 | `routerAddrs.manager.gatewayV4Cidr` | 管理面，最可信内网 |
| `work` | 10 | `routerAddrs.work.gatewayV4Cidr` | 工作设备 |
| `main` | 20 | `routerAddrs.main.gatewayV4Cidr` | 主家庭内网 |
| `guest` | 80 | `routerAddrs.guest.gatewayV4Cidr` | 来宾网络，最严格隔离 |
| `iot` | 90 | `routerAddrs.iot.gatewayV4Cidr` | IoT 与电视等设备 |

所有内网段都同时发 IPv4 和 IPv6 RA。

### DNS 视角

- 路由器本机 DNS 指向 `127.0.0.1`。
- `mosdns` 监听 `:53`，是整个边界层的本地解析入口。
- 同一个主域名在不同来源网段下，会解析到不同地址：
  - tailnet 客户端优先看到 tailnet 地址
  - `work` 网段优先看到 `routerAddrs.work.gatewayV4`
  - `main` 网段优先看到 `routerAddrs.main.gatewayV4`
  - 其他本地来源默认看到 `routerAddrs.manager.gatewayV4`
- `guest` 是特例：
  - DHCP 直接下发公网 DNS
  - 不经本地 `mosdns`

### NAT 与访问控制

- IPv4 NAT 不是通过传统 `networking.nat`，而是由 `einat` 负责。
- `einat` 只对 `ppp0` 做 `nat44`，覆盖 `local.infra.routerAddrs.lanSupernetV4`。
- Full Cone NAT 端口池刻意避开了路由器自己对外服务端口。
- 横向访问策略由 `nftables` 的 `vlan_policy` 表明确约束。
- `guest` 基本只允许出网，不允许进入其他内网段。

## 推荐阅读顺序

### 1. 总装入口

- [base.nix](./base.nix)
  - 网络基础开关
  - 本机 DNS 指向
  - Vaultix 模板化的 `dae` 配置
  - ACME 与路由器级 secrets

### 2. 物理链路与 VLAN 骨架

- [interface/phys.nix](./interface/phys.nix)
  - 物理网卡 MAC 绑定
- [interface/bond.nix](./interface/bond.nix)
  - `bond0`
  - 所有 VLAN 挂载点

### 3. 出口层

- [interface/external/wan.nix](./interface/external/wan.nix)
  - 上游 VLAN 100
  - 出口前的三层接入地址
- [interface/external/ppp.nix](./interface/external/ppp.nix)
  - PPPoE 拨号
  - PPP 用户名/密码模板
  - `ppp0` 的 IPv6/默认路由
  - 出口 MSS 修正
- [interface/external/sqm.nix](./interface/external/sqm.nix)
  - `cake`
  - `ifb4ppp0`
  - 上下行整形

### 4. 内网分段

- `./interface/internal/*/network.nix`
  - 各 VLAN 的地址、RA、路由器角色
- `./interface/internal/*/dhcp.nix`
  - 各网段 DHCP 池、网关、DNS、NTP

每个分段的职责很明确：

- `manager`
  - 管理网
  - 拥有更高的横向访问权限
- `work`
  - 工作设备网
  - 解析优先落到 `routerAddrs.work.gatewayV4`
- `main`
  - 主要家庭设备网
  - 解析优先落到 `routerAddrs.main.gatewayV4`
- `iot`
  - IoT 与电视等设备
  - 允许被 `manager` / `main` 有选择访问
- `guest`
  - 来宾网
  - DHCP 直接给公网 DNS
  - 被防火墙明确压制横向访问

### 5. 名称解析与出口分流

- [dns-mosdns.nix](./dns-mosdns.nix)
  - 本地域名与公网服务 host 映射
  - 按来源网段返回不同结果
  - 国内/国外上游分流
  - NextDNS profile 注入
- [router.dae](./router.dae)
  - `dae` 的实际分流规则模板源文件
  - 出口代理策略的真实规则内容在这里

### 6. NAT 与隔离策略

- [egress-nat.nix](./egress-nat.nix)
  - `einat`
  - Full Cone NAT
  - Hairpin
- [segment-firewall.nix](./segment-firewall.nix)
  - 跨网段访问矩阵
  - 出口方向白名单
  - `guest` 隔离

### 7. 性能与运行时调优

- [kernel-sysctl.nix](./kernel-sysctl.nix)
  - 转发
  - BBR
  - conntrack
  - 缓冲区与 backlog
  - hugepages
- [performance-dispatcher.nix](./performance-dispatcher.nix)
  - `ethtool`
  - Ring Buffer
  - 中断合并
  - RPS/RFS

## 文件职责速查

| 文件 | 主要职责 | 修改时要注意什么 |
| --- | --- | --- |
| `base.nix` | 路由器网络基础开关与共享 secrets/template 接入点 | 这里是边界层总装，不要把分段细节继续堆进来 |
| `dns-mosdns.nix` | DNS 策略、本地域名解析、上游分流 | 域名返回结果与网段来源强耦合，改前先确认客户端来源 |
| `router.dae` | 代理/分流规则模板源 | 这是热点文件，后续更适合模板化而不是继续混杂个人标识 |
| `egress-nat.nix` | `einat` 出口 NAT | 这里和 `segment-firewall.nix` 要配合理解 |
| `segment-firewall.nix` | 跨分段访问矩阵 | 改这里容易误伤真实家庭网络路径 |
| `kernel-sysctl.nix` | 系统级网络性能参数 | 这是硬件与实际流量规模相关的调优，不要轻易通用化 |
| `performance-dispatcher.nix` | 网卡运行时优化 | 依赖当前 NIC/驱动行为 |
| `interface/phys.nix` | 物理网卡识别 | 和主板/NIC 绑定 |
| `interface/bond.nix` | Bond 与 VLAN 挂载骨架 | 改这里会影响所有网段 |
| `interface/external/wan.nix` | 上游 VLAN 与外层地址 | 受光猫/交换机/上级网络影响 |
| `interface/external/ppp.nix` | PPPoE、默认路由、MSS | 改错直接影响上网 |
| `interface/external/sqm.nix` | 出口整形与拥塞控制 | 和当前链路带宽、运营商、上游 MTU 相关 |
| `interface/internal/*/network.nix` | 分段地址、RA | 改错会影响整段设备 |
| `interface/internal/*/dhcp.nix` | 地址池与下发策略 | 改错会影响该分段终端入网 |

## 当前策略摘要

### 分段访问关系

- `manager` 可以访问 `main` / `work` / `iot`
- `main` 可以访问 `iot`
- 各分段都可以出 `wan` 和 `ppp0`
- `guest` 只允许作为来宾出网，不参与横向访问

### 路由器本机服务入口

- 路由器本机服务端口只在 `manager` / `main` / `work` / `iot` 这些内网接口上显式放行。
- `ts0` 作为 tailnet 入口也使用显式白名单，但不被视作“完全可信接口”。
- 当前 `ts0` 只显式开放 `25565/tcp`。
- `guest` 不接受指向路由器本机服务的直接访问。
- `ppp0` 被当作纯 WAN 边界处理：
  默认不接受任何指向路由器本机服务的入站访问。
- 如果未来确实要从公网直接开放某个本机服务，应当在这里显式修改，而不是依赖别处顺手开的全局端口。
- 如果未来要从 tailnet 进入更多 router-local 服务，也应当把端口加到 `ts0` 白名单，而不是把 `ts0` 直接放成 trusted interface。

### 分段互访矩阵

| 来源 \\ 目标 | `manager` | `main` | `work` | `iot` | `guest` | `wan` / `ppp0` |
| --- | --- | --- | --- | --- | --- | --- |
| `manager` | 允许 | 允许 | 允许 | 允许 | 拒绝 | 允许 |
| `main` | 拒绝 | 允许 | 拒绝 | 允许 | 拒绝 | 允许 |
| `work` | 拒绝 | 拒绝 | 允许 | 拒绝 | 拒绝 | 允许 |
| `iot` | 拒绝 | 拒绝 | 拒绝 | 允许 | 拒绝 | 允许 |
| `guest` | 拒绝 | 拒绝 | 拒绝 | 拒绝 | 拒绝 | 允许 |

补充说明：

- `guest -> guest` 当前也不会被显式放行，所以它不是一个“可横向互通的来宾网”。
- `ts0 -> router-local services` 当前只显式放行 `25565/tcp`。
- headscale ACL 负责“谁能打哪些 tailnet 端口”，但 router 本机 firewall 仍然保留“哪些端口值得在 `ts0` 上暴露”的最终裁剪权。
- `ppp0 -> router-local services` 默认直接丢弃，不接受普通本机服务入站。
- `ppp0 -> { manager, main, work, iot, guest }` 存在一条特判：
  仅当流量命中 `einat` 的 Full Cone NAT 端口池时，才允许从公网侧进入对应内网接口。
- 这条公网回流例外并不是普通开放入站，而是为了让 `einat` 的 NAT 映射在 netfilter 层被显式放行。

### DNS 策略

- tailnet 内解析优先走 tailnet 地址
- `work` / `main` / 其他本地来源分别返回不同内网地址
- 中国域名优先走国内上游
- 其他域名先走境外上游，再 fallback 到国内

### DNS 返回矩阵

| 客户端来源 | `controlPlaneHost` / `headplaneHost` / `planarallyHost` | `domain:${primaryDomain}` | DNS 上游策略 |
| --- | --- | --- | --- |
| tailnet `100.64.0.0/10` | `controlPlaneHost -> tailnet IPv4` | 整个主域优先返回 control-plane tailnet IPv4 | 本地 hosts 命中后直接返回 |
| `work` segment (`routerAddrs.work.subnetV4`) | 三个公网服务 host 返回 `aliyun` 公网 IPv4 | 主域优先返回 `routerAddrs.work.gatewayV4` | 先本地 hosts，再按域名类别分流 |
| `main` segment (`routerAddrs.main.subnetV4`) | 三个公网服务 host 返回 `aliyun` 公网 IPv4 | 主域优先返回 `routerAddrs.main.gatewayV4` | 先本地 hosts，再按域名类别分流 |
| 其他本地来源 | 三个公网服务 host 返回 `aliyun` 公网 IPv4 | 主域优先返回 `routerAddrs.manager.gatewayV4` | 先本地 hosts，再按域名类别分流 |
| `guest` | 不经过本地 `mosdns` | 不经过本地 `mosdns` | DHCP 直接下发公网 DNS |

补充说明：

- `qname $geosite-cn` 直接走国内上游。
- 其他域名先走境外上游，再 fallback 到国内上游。
- `NextDNS profile` 只参与境外上游链路，不直接替代本地域名映射。

### DHCP / 本地 DNS 下发矩阵

| 分段 | IPv4 DHCP DNS | IPv6 RA DNS | 备注 |
| --- | --- | --- | --- |
| `manager` | `routerAddrs.manager.gatewayV4` | `fe80::1` | 管理网，保留静态保留地址 |
| `work` | `routerAddrs.work.gatewayV4` | `fe80::1` | 解析优先落到 work 段地址 |
| `main` | `routerAddrs.main.gatewayV4` | `fe80::1` | 解析优先落到 main 段地址 |
| `iot` | `routerAddrs.iot.gatewayV4` | `fe80::1` | 仍走本地 DNS，但隔离更强 |
| `guest` | `119.29.29.29` | 未显式下发 DNS | 刻意绕过本地 `mosdns` |

### 出口策略

- 默认公网出口是 PPPoE 的 `ppp0`
- `einat` 承担 IPv4 NAT
- `cake + ifb` 承担整形
- `dae` 承担更高层的分流与代理策略

### 出口决策矩阵

| 流量类别 | 处理结果 | 备注 |
| --- | --- | --- |
| `systemd-networkd` 自身流量 | `direct` | 避免底层网络控制面被代理 |
| DNS 目的端口 `53` | `must_rules` | 交给强制规则链，不走普通代理选择 |
| 非白名单 MAC | `direct` | 当前 `dae` 只拦截特定设备，其他设备直接放行 |
| `1.1.1.1` / `1.0.0.1` / `45.90.28.0` / `nextdns.io` / `one.one.one.one` | `proxy` | 这些是 DNS/NextDNS 相关流量，强制进代理组 |
| `nixos.org` / `cachix.org` / `attic.xuyh0120.win` | `us` | 构建缓存相关流量优先走美国节点组 |
| `unity.com` / `unity3d.com` / `unityusercontent.com` | `unity_web` | 限定在美国/日本节点组，避免被 HK 或境内路径带到 Unity 中国站/CDN |
| 私网 / 组播 / IPv6 组播 | `direct(must)` | 严格本地直连 |
| `geosite:cn` / `geoip:cn` / `apple-cn` / `google-cn` / `tld-cn` / `category-games@cn` | `direct` | 中国域名和中国 IP 默认直连 |
| `ffxiv.wang` | `direct` | Dalamud 例外直连 |
| `@DAE_DIRECT_IP_SET@` | `direct` | 私有直连 IP 列表 |
| 其他未命中流量 | `proxy` | 默认回退到代理组 |

### 服务级运行时依赖矩阵

| 服务 | 运行时模板 | 依赖的 secret | systemd 依赖 |
| --- | --- | --- | --- |
| `dae` | `/run/vaultix/router.dae` | `dae-subscription`、`dae-direct-ip-set` | `after/requires vaultix-activate.service` |
| `mosdns` | `/run/vaultix/router-mosdns.json` | `mosdns-nextdns-profile` | `after/requires vaultix-activate.service` |
| `pppd-unicom` | `/run/vaultix/pppoe-unicom-auth.conf` | `pppoe-unicom-name`、`pppoe-unicom-password` | `after/requires vaultix-activate.service` |

这意味着：

- 这三项不是“只要评估通过就一定能启动”的普通配置，它们都依赖 Vaultix 在运行时把模板真正落到 `/run`。
- 如果后续再加边界层关键服务，优先沿用这套模式：
  配置模板、secret 来源、systemd 依赖关系都显式写出来。

## 修改时的最低心智模型

如果只是想快速判断一个改动该落在哪一层，可以按下面这个顺序想：

1. 这是物理链路 / VLAN / 地址问题吗？
   那先看 `interface/`
2. 这是名字解析与域名可达性问题吗？
   那先看 `dns-mosdns.nix`
3. 这是公网出口与上网问题吗？
   那先看 `ppp.nix`、`sqm.nix`、`egress-nat.nix`、`router.dae`
4. 这是网段之间互通/隔离问题吗？
   那先看 `segment-firewall.nix`
5. 这是吞吐、延迟、队列、conntrack 这类性能问题吗？
   那先看 `kernel-sysctl.nix` 和 `performance-dispatcher.nix`

## 这个目录不追求什么

- 不追求抽象成一套可复用家庭网络模块
- 不追求隐藏硬件与环境绑定
- 不追求把所有网络逻辑折叠到一个“大而全模块”

这个目录更适合被理解为：

一份围绕当前 `router` 机器真实拓扑展开的、可读的边界层实现。
