set shell := ["bash", "-euo", "pipefail", "-c"]

# NixOS infrastructure justfile

# 默认主机
default_host := "main"

# 常用远程目标（通过本机 SSH 别名解析）
router_target := "router"
aliyun_target := "aliyun"
greencloud_target := "greencloud"

# 通用命令参数
rebuild_cmd := "nixos-rebuild"
rebuild_args := "--accept-flake-config --log-format internal-json -v --sudo --option access-tokens 'github.com=$(gh auth token)'"
nix_eval_args := "--accept-flake-config --option access-tokens 'github.com=$(gh auth token)'"
nix_build_args := "--accept-flake-config --log-format internal-json -v --option access-tokens 'github.com=$(gh auth token)'"
nom_cmd := "nom --json"

# 默认命令：显示帮助
default:
    @just --list

# ============ 本地构建与切换 ============

# 构建指定主机配置（默认 main）
build host=default_host:
    {{rebuild_cmd}} build {{rebuild_args}} --flake '.#{{host}}' |& {{nom_cmd}}

# 测试配置（激活但不设为启动默认）
test host=default_host:
    {{rebuild_cmd}} test {{rebuild_args}} --flake '.#{{host}}' |& {{nom_cmd}}

# 切换到新配置
switch host=default_host:
    {{rebuild_cmd}} switch {{rebuild_args}} --flake '.#{{host}}' |& {{nom_cmd}}

# 设置为下次启动配置（不立即激活）
boot host=default_host:
    {{rebuild_cmd}} boot {{rebuild_args}} --flake '.#{{host}}' |& {{nom_cmd}}

# ============ 远程部署 ============

# 本地构建指定主机配置，并输出 system toplevel store path
build-storepath host=default_host:
    #!/usr/bin/env bash
    nix build {{nix_build_args}} \
      --no-link \
      ".#nixosConfigurations.{{host}}.config.system.build.toplevel" |& {{nom_cmd}} >&2

    nix path-info {{nix_eval_args}} \
      ".#nixosConfigurations.{{host}}.config.system.build.toplevel" | tail -n 1

# 使用预构建的 system closure 远程切换指定配置到目标主机
rswitch-path host=default_host target="" store_path="":
    #!/usr/bin/env bash
    if [ -z "{{target}}" ]; then
      echo "rswitch-path requires target=<host-or-ip>" >&2
      exit 1
    fi

    if [ -z "{{store_path}}" ]; then
      echo "rswitch-path requires store_path=/nix/store/..." >&2
      exit 1
    fi

    printf '==> switching %s on %s from prebuilt closure %s\n' "{{host}}" "{{target}}" "{{store_path}}"
    {{rebuild_cmd}} switch \
      --log-format internal-json \
      -v \
      --sudo \
      --no-reexec \
      --target-host "{{target}}" \
      --store-path "{{store_path}}" |& {{nom_cmd}}

# 远程切换指定配置到目标主机
rswitch host=default_host target="":
    #!/usr/bin/env bash
    if [ -z "{{target}}" ]; then
      echo "rswitch requires target=<host-or-ip>" >&2
      exit 1
    fi

    printf '==> building nixos closure for %s locally\n' "{{host}}"
    store_path="$(just --quiet build-storepath "{{host}}")"

    if [ -z "$store_path" ]; then
      echo "failed to resolve built store path for {{host}}" >&2
      exit 1
    fi

    just rswitch-path "{{host}}" "{{target}}" "$store_path"

# 远程切换全部服务器；先全部本地构建，再统一远端激活
allrswitch:
    #!/usr/bin/env bash
    set -euo pipefail

    hosts=(router aliyun greencloud)
    declare -A targets=(
      [router]="{{router_target}}"
      [aliyun]="{{aliyun_target}}"
      [greencloud]="{{greencloud_target}}"
    )
    declare -A store_paths=()

    for host in "${hosts[@]}"; do
      printf '\n===== local build: %s =====\n' "$host"
      store_paths["$host"]="$(just --quiet build-storepath "$host")"
      printf '[READY] %s -> %s\n' "$host" "${store_paths[$host]}"
    done

    for host in "${hosts[@]}"; do
      printf '\n===== remote switch: %s (%s) =====\n' "$host" "${targets[$host]}"
      just rswitch-path "$host" "${targets[$host]}" "${store_paths[$host]}"
    done

# ============ 批量操作 ============

# 构建全部主机配置
allbuild:
    just build main
    just build router
    just build aliyun
    just build greencloud

# 构建全部配置并部署本机与远程节点
allswitch:
    just allbuild
    just switch
    just allrswitch

# 兼容旧名字
build-all:
    just allbuild

# ============ Flake 与 Secrets ============

# 检查 flake
check:
    nix flake check --accept-flake-config

# 检查 flake（过滤已知且可接受的 warning，更适合日常人工阅读）
check-clean:
    #!/usr/bin/env bash
    tmp="$(mktemp)"
    trap 'rm -f "$tmp"' EXIT

    if nix flake check --accept-flake-config --no-build >"$tmp" 2>&1; then
      :
    else
      status=$?
      grep -vE "warning: unknown flake output '(vaultix|modules)'|warning: The check omitted these incompatible systems:|Use '--all-systems' to check all\\." "$tmp" || true
      exit "$status"
    fi

    grep -vE "warning: unknown flake output '(vaultix|modules)'|warning: The check omitted these incompatible systems:|Use '--all-systems' to check all\\." "$tmp" || true

# 检查 flake（所有系统）
check-all:
    nix flake check --accept-flake-config --all-systems

# 面向部署前的人类预检：刷新 flake、跑目标相关 checks、并无 sudo 构建目标系统
preflight host=default_host:
    #!/usr/bin/env bash
    set -euo pipefail

    just write-flake

    checks=(
      ".#checks.x86_64-linux.generated-flake-synced"
      ".#checks.x86_64-linux.nixos-{{host}}-eval"
      ".#checks.x86_64-linux.{{host}}-vaultix-cache-nonempty"
      ".#checks.x86_64-linux.{{host}}-reverse-proxy-upstreams-local"
    )

    case "{{host}}" in
      main)
        checks+=(
          ".#checks.x86_64-linux.main-private-connectivity-targets"
          ".#checks.x86_64-linux.main-qq-launcher-consistency"
          ".#checks.x86_64-linux.main-private-connectivity-template"
        )
        ;;
      router)
        checks+=(
          ".#checks.x86_64-linux.router-dae-template"
          ".#checks.x86_64-linux.router-dae-config-validates"
          ".#checks.x86_64-linux.router-mosdns-template"
          ".#checks.x86_64-linux.router-mosdns-config-parses"
          ".#checks.x86_64-linux.router-pppoe-auth-template"
          ".#checks.x86_64-linux.router-ai-public-endpoints"
          ".#checks.x86_64-linux.router-ai-lifecycle-bindings"
          ".#checks.x86_64-linux.router-ai-backend-topology"
        )
        ;;
      aliyun)
        checks+=(
          ".#checks.x86_64-linux.aliyun-control-plane-public-identity"
          ".#checks.x86_64-linux.aliyun-control-plane-config-path-binding"
          ".#checks.x86_64-linux.aliyun-control-plane-local-resolution"
          ".#checks.x86_64-linux.aliyun-control-plane-derp-public-endpoint"
          ".#checks.x86_64-linux.aliyun-control-plane-headplane-config-shape"
          ".#checks.x86_64-linux.aliyun-control-plane-headscale-compatible-config"
        )
        ;;
      greencloud)
        checks+=(
          ".#checks.x86_64-linux.greencloud-dokuwiki-public-identity"
          ".#checks.x86_64-linux.greencloud-public-node-ipv4-binding"
        )
        ;;
    esac

    printf '==> building preflight checks for %s\n' "{{host}}"
    nix build {{nix_eval_args}} --no-link "${checks[@]}"

    printf '==> building nixos configuration for %s\n' "{{host}}"
    nix build {{nix_build_args}} --no-link ".#nixosConfigurations.{{host}}.config.system.build.toplevel" |& {{nom_cmd}}

# 批量执行远程主机部署前预检，并输出汇总结果
remote-preflight:
    #!/usr/bin/env bash
    set -euo pipefail

    hosts=(router aliyun greencloud)
    failed=()

    for host in "${hosts[@]}"; do
      printf '\n===== preflight: %s =====\n' "$host"
      if just preflight "$host"; then
        printf '[OK] %s\n' "$host"
      else
        printf '[FAIL] %s\n' "$host" >&2
        failed+=("$host")
      fi
    done

    printf '\n===== remote preflight summary =====\n'
    if [ "${#failed[@]}" -eq 0 ]; then
      printf '[OK] all remote hosts passed: %s\n' "${hosts[*]}"
      exit 0
    fi

    printf '[FAIL] failed hosts: %s\n' "${failed[*]}" >&2
    exit 1

# 对全部主机执行部署前预检，并输出汇总结果
allpreflight:
    #!/usr/bin/env bash
    hosts=(main router aliyun greencloud)
    failed=()

    for host in "${hosts[@]}"; do
      printf '\n===== preflight: %s =====\n' "$host"
      if just preflight "$host"; then
        printf '[OK] %s\n' "$host"
      else
        printf '[FAIL] %s\n' "$host" >&2
        failed+=("$host")
      fi
    done

    printf '\n===== full preflight summary =====\n'
    if [ "${#failed[@]}" -eq 0 ]; then
      printf '[OK] all hosts passed: %s\n' "${hosts[*]}"
      exit 0
    fi

    printf '[FAIL] failed hosts: %s\n' "${failed[*]}" >&2
    exit 1

# 更新 flake 输入（不指定输入则更新所有，可指定一个或多个输入）
update *inputs:
    #!/usr/bin/env bash
    if [ -z "{{inputs}}" ]; then
      nix flake update --option access-tokens "github.com=$(gh auth token)"
    else
      for input in {{inputs}}; do
        nix flake update --option access-tokens "github.com=$(gh auth token)" "$input"
      done
    fi

# 显示 flake 输出
show:
    nix flake show

# 重新生成 flake.nix
write-flake:
    nix run .'#write-flake'

# 重新加密 Vaultix secret
renc:
    nix run .'#vaultix'.app.x86_64-linux.renc

# 编辑指定 secret
edit-secret secrets:
    nix run .'#vaultix'.app.x86_64-linux.edit -- {{secrets}}

# ============ 调试与检查 ============

# 构建并显示与当前系统的差异
diff host=default_host:
    just build {{host}}
    nix store diff-closures /run/current-system ./result

# 进入 nix repl 并加载当前 flake
repl:
    nix repl --expr 'builtins.getFlake (toString ./.)'

# ============ Git 工作流 ============

# 拉取 next 分支最新代码
pull:
    git pull origin next

# 切换到 stage 分支
stage:
    git checkout stage

# 切换到 next 分支
next:
    git checkout next

# 合并 stage 到 next
merge-stage:
    git checkout next
    git merge stage

# ============ 清理与维护 ============

# 清理旧 generations
gc:
    sudo nix-collect-garbage -d

# 清理指定天数前的 generations
gc-old days="30":
    sudo nix-collect-garbage --delete-older-than {{days}}d

# 优化 nix store
optimize:
    sudo nix-store --optimise

# ============ 快捷入口 ============

# 快速构建并测试 main
bt:
    just build main
    just test main

# 快速构建并切换 main
bs:
    just build main
    just switch main
