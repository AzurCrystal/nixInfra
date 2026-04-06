{ ... }:
{
  flake.modules.nixos.forgejo =
    {
      config,
      pkgs,
      lib,
      ...
    }:
    let
      numInstances = 1;
      runnerInstanceNames = builtins.genList (n: "nix${builtins.toString n}") numInstances;
      systemdRunnerNames = builtins.genList (n: "forgejo-runner-nix${builtins.toString n}") numInstances;
      storeDeps = pkgs.runCommand "store-deps" { } ''
        mkdir -p $out/bin
        for dir in ${
          toString [
            pkgs.coreutils
            pkgs.findutils
            pkgs.gnugrep
            pkgs.gawk
            pkgs.git
            pkgs.nix
            pkgs.bash
            pkgs.jq
            pkgs.nodejs
          ]
        }; do
          for bin in "$dir"/bin/*; do
            ln -s "$bin" "$out/bin/$(basename "$bin")"
          done
        done

        mkdir -p $out/etc/ssl/certs
        cp -a "${pkgs.cacert}/etc/ssl/certs/ca-bundle.crt" $out/etc/ssl/certs/ca-bundle.crt
      '';
    in
    {
      config = {
        systemd.services =
          lib.genAttrs systemdRunnerNames
            (name: {
              after = [
                "${name}-token.service"
                "forgejo-runner-nix-image.service"
              ];
              requires = [
                "${name}-token.service"
                "forgejo-runner-nix-image.service"
              ];

              serviceConfig = {
                AmbientCapabilities = "";
                CapabilityBoundingSet = "";
                DeviceAllow = "";
                NoNewPrivileges = true;
                PrivateDevices = true;
                PrivateMounts = true;
                PrivateTmp = true;
                PrivateUsers = true;
                ProtectClock = true;
                ProtectControlGroups = true;
                ProtectHome = true;
                ProtectHostname = true;
                ProtectKernelLogs = true;
                ProtectKernelModules = true;
                ProtectKernelTunables = true;
                ProtectSystem = "strict";
                RemoveIPC = true;
                RestrictNamespaces = true;
                RestrictRealtime = true;
                RestrictSUIDSGID = true;
                UMask = "0066";
                ProtectProc = "invisible";
                SystemCallFilter = [
                  "~@clock"
                  "~@cpu-emulation"
                  "~@module"
                  "~@mount"
                  "~@obsolete"
                  "~@raw-io"
                  "~@reboot"
                  "~@swap"
                  "~@privileged"
                  "~capset"
                  "~setdomainname"
                  "~sethostname"
                ];
                SupplementaryGroups = [ "podman" ];
                RestrictAddressFamilies = [
                  "AF_INET"
                  "AF_INET6"
                  "AF_UNIX"
                  "AF_NETLINK"
                ];
                PrivateNetwork = false;
                MemoryDenyWriteExecute = false;
                ProcSubset = "all";
                LockPersonality = false;
                DynamicUser = true;
              };
            });

        services.gitea-actions-runner.package = pkgs.forgejo-runner;

        services.gitea-actions-runner.instances =
          lib.genAttrs runnerInstanceNames
            (name: {
              enable = true;
              name = "nix-runner";
              url = config.services.forgejo.settings.server.ROOT_URL;
              tokenFile = "/var/lib/forgejo-registration/forgejo-runner-${name}-token";
              labels = [ "nix:docker://forgejo-runner-nix" ];
              settings = {
                container.options = "-e NIX_BUILD_SHELL=/bin/bash -e PAGER=cat -e PATH=/bin -e SSL_CERT_FILE=/etc/ssl/certs/ca-bundle.crt --device /dev/kvm -v /nix:/nix -v ${storeDeps}/bin:/bin -v ${storeDeps}/etc/ssl:/etc/ssl --user nixuser --device=/dev/kvm";
                container.network = "host";
                container.valid_volumes = [
                  "/nix"
                  "${storeDeps}/bin"
                  "${storeDeps}/etc/ssl"
                ];
              };
            });
      };
    };
}
