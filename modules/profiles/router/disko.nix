{ ... }:
{
  flake.modules.nixos.router = {
    disko.devices = {
      disk = {
        main = {
          # Crucial P3 Plus 1T
          device = "/dev/disk/by-id/nvme-CT1000P3PSSD8_241247EE3C3D";
          type = "disk";
          content = {
            type = "gpt";
            partitions = {
              ESP = {
                size = "1G";
                type = "EF00";
                content = {
                  type = "filesystem";
                  format = "vfat";
                  mountpoint = "/boot";
                  mountOptions = [ "umask=0077" ];
                };
              };
              zfs = {
                size = "100%";
                content = {
                  type = "zfs";
                  pool = "rpool";
                };
              };
            };
          };
        };
        mirr = {
          device = "/dev/disk/by-id/nvme-CT1000P3PSSD8_25044DB3C442";
          type = "disk";
          content = {
            type = "gpt";
            partitions = {
              ESP = {
                size = "1G";
                type = "EF00";
                content = {
                  type = "filesystem";
                  format = "vfat";
                  #mountpoint = "/boot";
                  mountOptions = [ "umask=0077" ];
                };
              };
              zfs = {
                size = "100%";
                content = {
                  type = "zfs";
                  pool = "rpool";
                };
              };
            };
          };
        };
        sd-1 = {
          device = "/dev/disk/by-id/ata-MK0800GCTZB_BTTV4206064C800JGN";
          type = "disk";
          content = {
            type = "gpt";
            partitions = {
              zfs = {
                size = "100%";
                content = {
                  type = "zfs";
                  pool = "spool";
                };
              };
            };
          };
        };
        hd-1 = {
          device = "/dev/disk/by-id/ata-ST2000VN004-2E4164_Z529SQ5H";
          type = "disk";
          content = {
            type = "gpt";
            partitions = {
              zfs = {
                size = "100%";
                content = {
                  type = "zfs";
                  pool = "hpool";
                };
              };
            };
          };
        };
        hd-2 = {
          device = "/dev/disk/by-id/ata-TOSHIBA_HDWD120_Y91XPJ2AS";
          type = "disk";
          content = {
            type = "gpt";
            partitions = {
              zfs = {
                size = "100%";
                content = {
                  type = "zfs";
                  pool = "hpool";
                };
              };
            };
          };
        };
        hd-3 = {
          device = "/dev/disk/by-id/ata-ST2000VX000-1ES164_Z4Z5W93R";
          type = "disk";
          content = {
            type = "gpt";
            partitions = {
              zfs = {
                size = "100%";
                content = {
                  type = "zfs";
                  pool = "hpool";
                };
              };
            };
          };
        };
        hd-4 = {
          device = "/dev/disk/by-id/ata-ST2000VM003-1CT164_W1H0L9NE";
          type = "disk";
          content = {
            type = "gpt";
            partitions = {
              zfs = {
                size = "100%";
                content = {
                  type = "zfs";
                  pool = "hpool";
                };
              };
            };
          };
        };
      };
      zpool = {
        rpool = {
          type = "zpool";
          mode = "mirror";
          rootFsOptions = {
            #direct = "always"; # ZFS v2.3.0
            acltype = "posixacl";
            atime = "off";
            compression = "zstd-9";
            mountpoint = "none";
            xattr = "sa";
            dnodesize = "auto";
            normalization = "formD";
          };
          options.ashift = "12";

          datasets = {
            ################
            # NixOS System #
            ################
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
            ##########################
            # NixOS Data (Not Wiped) #
            ##########################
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
            "data/work" = rec {
              type = "zfs_fs";
              options = {
                recordsize = "64k";
                compression = "zstd-9";
                canmount = "on";
                mountpoint = "/opt/work";
              };
              postMountHook = "chown nobody:nogroup ${options.mountpoint}";
            };
          };
        };
        spool = {
          type = "zpool";
          rootFsOptions = {
            acltype = "posixacl";
            atime = "off";
            compression = "zstd-9";
            mountpoint = "/mnt/spool";
            xattr = "sa";
            dnodesize = "auto";
            normalization = "formD";
          };
          options.ashift = "12";
          datasets = {
            "data" = {
              type = "zfs_fs";
              options = {
                mountpoint = "none";
              };
            };
            "data/loki" = rec {
              type = "zfs_fs";
              options = {
                recordsize = "64k";
                compression = "zstd-19";
                canmount = "on";
                mountpoint = "/opt/loki";
              };
              postMountHook = "chown -R loki:loki ${options.mountpoint}";
            };
            "data/containers" = {
              type = "zfs_fs";
              options = {
                mountpoint = "/var/lib/containers";
                canmount = "on";
              };
            };
            "data/ai" = {
              type = "zfs_fs";
              options = {
                mountpoint = "/opt/ai";
                canmount = "off";
              };
            };
            "data/ai/memory" = rec {
              type = "zfs_fs";
              options = {
                recordsize = "8k";
                compression = "lz4";
                atime = "off";
                logbias = "latency";
                mountpoint = "/opt/ai/memory";
                canmount = "on";
              };
              postMountHook = "chown -R mcp-memory-service:mcp-memory-service ${options.mountpoint}";
            };
            "data/ai/lightrag" = rec {
              type = "zfs_fs";
              options = {
                recordsize = "64k";
                compression = "zstd-9";
                atime = "off";
                mountpoint = "/opt/ai/lightrag";
                canmount = "on";
              };
              postMountHook = ''
                install -d -m 0750 -o lightrag -g lightrag ${options.mountpoint}
                install -d -m 0750 -o lightrag -g lightrag ${options.mountpoint}/input
                install -d -m 0750 -o lightrag -g lightrag ${options.mountpoint}/log
              '';
            };
            "data/ai/neo4j" = rec {
              type = "zfs_fs";
              options = {
                recordsize = "16k";
                compression = "lz4";
                atime = "off";
                logbias = "latency";
                mountpoint = "/opt/ai/neo4j";
                canmount = "on";
              };
              postMountHook = "install -d -m 0750 -o neo4j -g neo4j ${options.mountpoint}";
            };
            "data/ai/qdrant" = rec {
              type = "zfs_fs";
              options = {
                mountpoint = "/opt/ai/qdrant";
                canmount = "off";
              };
            };
            "data/ai/qdrant/storage" = rec {
              type = "zfs_fs";
              options = {
                recordsize = "16k";
                compression = "lz4";
                atime = "off";
                logbias = "latency";
                mountpoint = "/opt/ai/qdrant/storage";
                canmount = "on";
              };
              postMountHook = "install -d -m 0750 -o qdrant -g qdrant ${options.mountpoint}";
            };
            "data/ai/qdrant/snapshots" = rec {
              type = "zfs_fs";
              options = {
                recordsize = "128k";
                compression = "zstd-9";
                atime = "off";
                mountpoint = "/opt/ai/qdrant/snapshots";
                canmount = "on";
              };
              postMountHook = "install -d -m 0750 -o qdrant -g qdrant ${options.mountpoint}";
            };
            "data/models" = rec {
              type = "zfs_fs";
              options = {
                compression = "zstd-19";
                mountpoint = "/opt/ollama";
                canmount = "on";
              };
              postMountHook = "chown -R ollama:ollama ${options.mountpoint}";
            };
            "data/attic" = rec {
              type = "zfs_fs";
              options = {
                compression = "zstd-19";
                mountpoint = "/var/lib/atticd";
                canmount = "on";
              };
              postMountHook = "chown -R atticd:atticd ${options.mountpoint}";
            };
          };
        };
        hpool = {
          type = "zpool";
          mode = {
            topology = {
              type = "topology";
              vdev = [
                {
                  mode = "raidz1";
                  members = [
                    "hd-1"
                    "hd-2"
                    "hd-3"
                    "hd-4"
                  ];
                }
              ];
            };
          };
          rootFsOptions = {
            acltype = "posixacl";
            atime = "off";
            compression = "zstd-19";
            mountpoint = "/mnt/hpool";
            xattr = "sa";
            dnodesize = "auto";
            normalization = "formD";
          };
          options.ashift = "12";
        };
      };
    };

    # Impermance needs persistence place to be mount at boot
    fileSystems."/nix/persistence".neededForBoot = true;

    services.zfs = {
      trim.enable = true;
      autoScrub.enable = true;
    };

    boot.zfs.extraPools = [
      "spool"
      "hpool"
    ];

  };

}
