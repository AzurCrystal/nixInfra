{ ... }:
{
  flake.modules.nixos.forgejo =
    {
      config,
      lib,
      ...
    }:
    let
      numInstances = 1;
      runnerTokenServiceNames = builtins.genList (n: "forgejo-runner-nix${builtins.toString n}-token") numInstances;
    in
    {
      config.systemd.services = lib.genAttrs runnerTokenServiceNames (name: {
        wantedBy = [ "multi-user.target" ];
        after = [ "forgejo.service" ];
        environment = {
          FORGEJO_CUSTOM = "/var/lib/forgejo/custom";
          FORGEJO_WORK_DIR = "/var/lib/forgejo";
        };
        script = ''
          set -euo pipefail
          token=$(${lib.getExe config.services.forgejo.package} actions generate-runner-token)
          echo "TOKEN=$token" > /var/lib/forgejo-registration/${name}
        '';
        unitConfig.ConditionPathExists = [ "!/var/lib/forgejo-registration/${name}" ];
        serviceConfig = {
          User = "forgejo";
          Group = "forgejo";
          StateDirectory = "forgejo-registration";
          Type = "oneshot";
          RemainAfterExit = true;
        };
      });
    };
}
