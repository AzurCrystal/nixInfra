{ inputs, ... }:
{
  flake-file.inputs = {
    preservation.url = "github:nix-community/preservation";
  };

  flake.modules.nixos.preservation =
    { config, lib, ... }:
    let
      userName = config.local.identity.username;
      preservationPath = "/nix/persistence";
    in
    {
      imports = [
        inputs.preservation.nixosModules.preservation
      ];

      config = lib.mkMerge [
        {
          preservation.enable = lib.mkDefault true;
        }
        (lib.mkIf config.preservation.enable {
          # This repository's preservation substrate assumes a volatile root
          # backed by a persistent ZFS dataset. Keep it inert on systems that
          # deliberately disable preservation, such as WSL.
          boot.initrd.systemd.services.zfs-rollback = {
            description = "Rollback ZFS root dataset to blank snapshot";
            wantedBy = [
              "initrd.target"
            ];
            after = [
              "zfs-import-rpool.service"
            ];
            before = [
              "sysroot.mount"
            ];
            path = [
              config.boot.zfs.package
            ];
            unitConfig.DefaultDependencies = "no";
            serviceConfig.Type = "oneshot";
            script = ''
              zfs rollback -r rpool/system/root@blank
            '';
          };

          preservation.preserveAt."${preservationPath}" = {
            commonMountOptions = [
              "x-gvfs-hide"
              "x-gdu.hide"
            ];
            directories = [
              "/var/log"
              {
                directory = "/var/lib/nixos";
                inInitrd = true;
                mountOptions = [
                  "bind"
                  "X-fstrim.notrim"
                  "x-gvfs-hide"
                  "x-gdu.hide"
                ];
              }
              {
                directory = "/etc/nixos";
                mountOptions = [
                  "bind"
                  "X-fstrim.notrim"
                  "x-gvfs-hide"
                  "x-gdu.hide"
                ];
              }
              "/var/lib/systemd/coredump"
              "/var/lib/bluetooth"
              "/var/lib/fprint"
              "/var/lib/libvirt"
              "/var/lib/power-profiles-daemon"
              "/var/lib/systemd/coredump"
              "/var/lib/systemd/rfkill"
              "/var/lib/systemd/timers"
            ];
            files = [
              {
                file = "/etc/machine-id";
                inInitrd = true;
                how = "symlink";
                configureParent = true;
              }
              {
                file = "/etc/ssh/ssh_host_rsa_key";
                how = "symlink";
                configureParent = true;
              }
              {
                file = "/etc/ssh/ssh_host_ed25519_key";
                how = "symlink";
                configureParent = true;
              }
              {
                file = "/etc/ssh/ssh_host_rsa_key.pub";
                how = "symlink";
                configureParent = true;
              }
              {
                file = "/etc/ssh/ssh_host_ed25519_key.pub";
                how = "symlink";
                configureParent = true;
              }
              {
                file = "/var/lib/systemd/random-seed";
                how = "symlink";
                inInitrd = true;
                configureParent = true;
              }
            ];
            users.${userName} = {
              commonMountOptions = [
                "x-gvfs-hide"
                "x-gdu.hide"
              ];
            };
          };

          systemd.suppressedSystemUnits = [ "systemd-machine-id-commit.service" ];

          systemd.services.systemd-machine-id-commit = {
            unitConfig.ConditionPathIsMountPoint = [
              ""
              "/persistent/etc/machine-id"
            ];
            serviceConfig.ExecStart = [
              ""
              "systemd-machine-id-setup --commit --root /persistent"
            ];
          };

          fileSystems."${preservationPath}".neededForBoot = true;
        })
      ];
    };
}
