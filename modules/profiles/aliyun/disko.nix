{ ... }:
{
  flake.modules.nixos.aliyun = {
    disko.devices = {
      disk = {
        main = {
          device = "/dev/vda";
          type = "disk";
          content = {
            type = "gpt";
            partitions = {
              boot = {
                size = "1M";
                type = "EF02";
              };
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
            "data/postgres" = rec {
              type = "zfs_fs";
              options = {
                recordsize = "8k";
                compression = "lz4";
                canmount = "on";
                mountpoint = "/var/lib/postgresql";
                logbias = "latency";
              };
              postMountHook = "chown postgres:postgres ${options.mountpoint}";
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
