{ lib, ... }:
{
  flake.modules.nixos.postgresql =
    { pkgs, ... }:
    {
      services.postgresql = {
        enable = true;
        package = pkgs.postgresql_17;
        enableTCPIP = true;
        settings = {
          full_page_writes = "off";
          wal_init_zero = "off";
          wal_recycle = "off";
          wal_sync_method = "open_datasync";
          timezone = "Asia/Shanghai";
          log_timezone = "Asia/Shanghai";
        };
        identMap = ''
          superuser_map root postgres
          superuser_map postgres postgres
          superuser_map /^(.*)$  \1
        '';
        authentication = lib.mkDefault ''
          local sameuser  all     peer      map=superuser_map
        '';
      };
    };
}
