{ inputs, ... }:
let
  # 可配置的 MAC 地址，修改这里即可
  qqMacAddress = "52:54:00:12:34:56";

  # 创建 QQ 沙箱配置的函数
  mkQQSandbox =
    pkgs:
    let
      mkNixPak = inputs.nixpak.lib.nixpak {
        inherit (pkgs) lib;
        inherit pkgs;
      };

      qqBundledSharpLib =
        pkgs.qq.overrideAttrs
          (
            old:
            let
              gccLibPath = pkgs.lib.makeLibraryPath [
                pkgs.stdenv.cc.cc
              ];
              glibLibPath = pkgs.lib.makeLibraryPath [
                pkgs.glib
              ];
              wrapperRuntimePath = pkgs.lib.makeLibraryPath [
                pkgs.glib
                pkgs.libx11
                pkgs.libxext
                pkgs.libuuid
                pkgs.stdenv.cc.cc
              ];
            in
            {
              nativeBuildInputs = old.nativeBuildInputs ++ [ pkgs.patchelf ];

              installPhase = pkgs.lib.replaceStrings
                [
                  ''
                    # Remove bundled libraries
                    rm -r $out/opt/QQ/resources/app/sharp-lib

                  ''
                ]
                [ "" ]
                old.installPhase;

              postFixup = (old.postFixup or "") + ''
                sharp_node="$out/opt/QQ/resources/app/sharp-linux-x64.node"
                wrapper_node="$out/opt/QQ/resources/app/wrapper.node"

                chmod u+w "$sharp_node" "$wrapper_node"

                # Keep QQ's bundled sharp/libvips shim. The nixpkgs package
                # normally rewrites these modules onto system libvips, but that
                # currently crashes image copy/paste paths under Linux QQ NT.
                ${pkgs.patchelf}/bin/patchelf \
                  --set-rpath '$ORIGIN/sharp-lib:${glibLibPath}:${gccLibPath}' \
                  "$sharp_node"

                ${pkgs.patchelf}/bin/patchelf \
                  --set-rpath '$ORIGIN:$ORIGIN/sharp-lib:$ORIGIN/../..:${wrapperRuntimePath}' \
                  "$wrapper_node"
              '';
            }
          );

      qqNoHotUpdate =
        pkgs.runCommandLocal "qq-no-hotupdate-${qqBundledSharpLib.version}" { } ''
          mkdir -p "$out"
          cp -a ${qqBundledSharpLib}/. "$out/"
          chmod -R u+w "$out"

          if [ -f "$out/share/applications/qq.desktop" ]; then
            substituteInPlace "$out/share/applications/qq.desktop" \
              --replace-fail "${qqBundledSharpLib}/bin/qq %U" "$out/bin/qq %U"
          fi

          tmp="$out/bin/qq.patched"
          while IFS= read -r line; do
            if [[ "$line" == *"qq-version-config.sh || true"* ]]; then
              cat >> "$tmp" <<'EOF'
qq_versions_dir="$HOME/.config/QQ/versions"
if [ -n "''${INTERNAL_VERSION:-}" ] && [ -d "$qq_versions_dir" ]; then
  for path in "$qq_versions_dir"/*; do
    [ -e "$path" ] || continue

    name="$(${pkgs.coreutils}/bin/basename "$path")"
    case "$name" in
      "''${INTERNAL_VERSION}"|config.json|channel.json|setting.json)
        continue
        ;;
      *.zip|*.zip.zip|*.*-*)
        ${pkgs.coreutils}/bin/rm -rf -- "$path"
        ;;
    esac
  done
fi

export PATH="${pkgs.coreutils}/bin:${pkgs.gnused}/bin:$PATH"
EOF
            fi
            printf '%s\n' "$line" >> "$tmp"
          done < "$out/bin/qq"

          mv "$tmp" "$out/bin/qq"
          substituteInPlace "$out/bin/qq" \
            --replace-fail "${qqBundledSharpLib}/opt/QQ/qq" "$out/opt/QQ/qq"
          chmod +x "$out/bin/qq"
        '';
    in
    mkNixPak {
      config =
        { sloth, ... }:
        {
          app.package = qqNoHotUpdate;
          app.binPath = "bin/qq";

          flatpak.appId = "com.tencent.QQ";

          bubblewrap = {
            network = true;
            shareIpc = true; # 允许共享 IPC，GPU 需要

            # Keep QQ on the X11/XWayland path for now. Native Wayland still
            # crashes in wrapper.node during image clipboard handling.
            env = {
              DISPLAY = sloth.envOr "DISPLAY" ":0";
              XAUTHORITY = sloth.envOr "XAUTHORITY" (sloth.concat' sloth.homeDir "/.Xauthority");
            };

            bind.rw = [
              (sloth.concat' sloth.homeDir "/.config/QQ")
              (sloth.concat' sloth.homeDir "/Downloads")
            ];

            bind.ro = [
              (sloth.concat' sloth.homeDir "/.pki")
              [
                (sloth.concat' sloth.homeDir "/.config/user-dirs.dirs")
                (sloth.concat' sloth.homeDir "/.config/user-dirs.dirs")
              ]
              [
                (sloth.concat' sloth.homeDir "/.config/gtk-3.0/settings.ini")
                (sloth.concat' sloth.homeDir "/.config/gtk-3.0/settings.ini")
              ]
              [
                (sloth.concat' sloth.homeDir "/.gtkrc-2.0")
                (sloth.concat' sloth.homeDir "/.gtkrc-2.0")
              ]
              [
                (sloth.concat' sloth.homeDir "/.config/fontconfig")
                (sloth.concat' sloth.homeDir "/.config/fontconfig")
              ]
              "/etc/fonts"
              "/run/dbus/system_bus_socket"
              "/tmp/.X11-unix"
              [
                (sloth.concat' sloth.runtimeDir "/doc")
                (sloth.concat' sloth.runtimeDir "/doc")
              ]
              [
                (sloth.envOr "XAUTHORITY" (sloth.concat' sloth.homeDir "/.Xauthority"))
                (sloth.envOr "XAUTHORITY" (sloth.concat' sloth.homeDir "/.Xauthority"))
              ]
              # 绑定 xdg-open 到 /usr/bin/xdg-open 供 QQ 调用
              # QQ 实际通过 PATH 查找裸命令 xdg-open，而不是固定调用 /usr/bin/xdg-open。
              [
                "${pkgs.flatpak-xdg-utils}/bin/xdg-open"
                "/run/current-system/sw/bin/xdg-open"
              ]
            ];

            sockets = {
              pipewire = true;
            };
          };

          # 使用 pasta 进行网络隔离，配置固定 MAC 地址
          pasta = {
            enable = true;
            mode = "transparent"; # 改为透明模式，减少网络限制
            # 只需要覆盖 MAC 地址，其他使用默认配置
            args = [
              "--mac-addr"
              qqMacAddress
            ];
          };

          gpu.enable = true;
          gpu.provider = "nixos"; # 使用 NixOS 的 GPU 驱动

          dbus.enable = true;
          dbus.policies = {
            "org.freedesktop.DBus" = "talk";
            "org.freedesktop.portal.*" = "talk";
            "org.kde.StatusNotifierWatcher" = "talk";
            "org.freedesktop.login1" = "talk"; # 登录管理器
            "org.freedesktop.systemd1" = "talk"; # systemd
          };
          timeZone = {
            enable = true;
            provider = "host";
          };
        };
    };
in
{
  flake-file.inputs.nixpak = {
    url = "github:nixpak/nixpak";
    inputs = {
      nixpkgs.follows = "nixpkgs";
      flake-parts.follows = "flake-parts";
    };
  };

  flake.modules.nixos.qq =
    { pkgs, config, ... }:
    let
      userName = config.local.identity.username;
      qq-sandboxed = mkQQSandbox pkgs;
    in
    {
      environment.systemPackages = [ qq-sandboxed.config.env ];

      preservation.preserveAt."/nix/persistence".users.${userName} = {
        directories = [ ".config/QQ" ];
      };
    };

  flake.modules.homeManager.qq =
    { pkgs, lib, ... }:
    let
      wlX11Clipsync = inputs.self.packages.${pkgs.stdenv.hostPlatform.system}."wl-x11-clipsync";
    in
    {
      home.packages = [ wlX11Clipsync ];

      systemd.user.services.wl-x11-clipsync = {
        Unit = {
          Description = "Sync Wayland and X11 clipboards for native-Wayland QQ";
          PartOf = [ "graphical-session.target" ];
          After = [ "graphical-session-pre.target" ];
        };

        Service = {
          ExecStart = lib.getExe wlX11Clipsync;
          Restart = "always";
          RestartSec = 1;
        };

        Install.WantedBy = [ "graphical-session.target" ];
      };
    };
}
