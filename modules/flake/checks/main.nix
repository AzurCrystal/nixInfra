{ inputs, lib, ... }:
{
  perSystem =
    { pkgs, system, ... }:
    let
      checksLib = inputs.self.lib.checks.forPerSystem { inherit pkgs system; };
      mainConfig = checksLib.configFor "main";

      mainQqLauncherConsistency = pkgs.runCommand "main-qq-launcher-consistency" { } ''
        system_path=${mainConfig.system.path}
        desktop_file="$system_path/share/applications/qq.desktop"
        bin_path="$system_path/bin/qq"

        if [ ! -e "$desktop_file" ]; then
          echo "qq.desktop not found in system path: $desktop_file" >&2
          exit 1
        fi

        if [ ! -e "$bin_path" ]; then
          echo "qq launcher not found in system path: $bin_path" >&2
          exit 1
        fi

        bin_target="$(${pkgs.coreutils}/bin/readlink -f "$bin_path")"
        desktop_exec="$(${pkgs.gnused}/bin/sed -n 's/^Exec=\([^[:space:]]*\).*/\1/p' "$desktop_file")"

        if [ -z "$desktop_exec" ]; then
          echo "failed to extract Exec= from $desktop_file" >&2
          exit 1
        fi

        desktop_target="$(${pkgs.coreutils}/bin/readlink -f "$desktop_exec")"

        if [ "$bin_target" != "$desktop_target" ]; then
          echo "qq launcher mismatch:" >&2
          echo "  bin/qq      -> $bin_target" >&2
          echo "  qq.desktop  -> $desktop_target" >&2
          exit 1
        fi

        case "$bin_target" in
          *-nixpak-*/bin/qq) ;;
          *)
            echo "qq launcher does not point at a nixpak wrapper: $bin_target" >&2
            exit 1
            ;;
        esac

        mkdir "$out"
      '';
    in
    {
      checks = lib.mkIf checksLib.enabled {
        main-private-connectivity-targets = pkgs.writeText "main-private-connectivity-targets.json" (
          builtins.toJSON mainConfig.local.infra.privateConnectivity.sshTargets
        );
        main-private-connectivity-template = checksLib.mkRenderedTextCheck
          "main-private-connectivity-template"
          mainConfig.vaultix.templates.operator-ssh-hosts.content;
        main-qq-launcher-consistency = mainQqLauncherConsistency;
      };
    };
}
