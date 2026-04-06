{ ... }:
{
  flake.modules.nixos.greencloud = {
    disko.devices = {
      disk = {
        main = {
          device = "/dev/vda";
          type = "disk";
          content = {
            type = "gpt";
            partitions = {
              ESP = {
                size = "512M";
                type = "EF00";
                content = {
                  type = "filesystem";
                  format = "vfat";
                  mountpoint = "/boot";
                  mountOptions = [ "umask=0077" ];
                };
              };
              root = {
                size = "100%";
                content = {
                  type = "zfs";
                  pool = "rpool";
                };
              };
            };
          };
        };
      };
      zpool = {
        rpool = {
          type = "zpool";
          rootFsOptions = {
            #direct = "always"; # ZFS v2.3.0
            acltype = "posixacl";
            atime = "off";
            compression = "zstd";
            mountpoint = "none";
            xattr = "sa";
            dnodesize = "auto";
            normalization = "formD";
          };
          options.ashift = "12";

          datasets = {
            "system" = {
              type = "zfs_fs";
              options = {
                mountpoint = "none";
                "com.sun:auto-snapshot" = "false";
              };
            };
            "system/nix" = {
              type = "zfs_fs";
              mountpoint = "/nix";
              options."com.sun:auto-snapshot" = "false";
            };
            "system/persistence" = {
              type = "zfs_fs";
              mountpoint = "/nix/persistence";
              options."com.sun:auto-snapshot" = "false";
            };
            "system/root" = {
              # Wiped at every boot
              type = "zfs_fs";
              mountpoint = "/";
              options."com.sun:auto-snapshot" = "false";
              postCreateHook = "zfs list -t snapshot -H -o name | grep -E '^rpool/system/root@blank$' || zfs snapshot rpool/system/root@blank";
            };
            "data" = {
              type = "zfs_fs";
              options = {
                mountpoint = "none";
              };
            };
            "data/containers" = {
              type = "zfs_fs";
              options = {
                mountpoint = "/var/lib/containers";
                canmount = "on";
              };
            };
          };
        };
      };
    };
    fileSystems."/nix/persistence".neededForBoot = true;
    boot.zfs.devNodes = "/dev/disk/by-path";
  };
}
