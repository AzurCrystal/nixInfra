{
  flake.modules.nixos.newApi =
    {
      config,
      lib,
      ...
    }:
    let
      cfg = config.local.services.newApi;
      effectiveLogDir = if cfg.logDir != null then cfg.logDir else "${cfg.dataDir}/logs";
      usesPostgres = builtins.elem cfg.database.backend [
        "postgres"
        "postgresql"
      ];
    in
    {
      config = lib.mkIf cfg.enable {
        assertions = [
          {
            assertion = lib.hasPrefix "/" cfg.dataDir;
            message = "local.services.newApi.dataDir must be an absolute path.";
          }
          {
            assertion = lib.hasPrefix "/" effectiveLogDir;
            message = "local.services.newApi.logDir must be an absolute path.";
          }
          {
            assertion = !cfg.nginx.enable || cfg.nginx.domain != null;
            message = "local.services.newApi.nginx.enable=true requires local.services.newApi.nginx.domain to be set.";
          }
          {
            assertion =
              cfg.database.backend != "dsn"
              || cfg.database.dsn != null
              || cfg.environmentFile != null
              || cfg.extraEnvironment ? SQL_DSN;
            message = ''
              local.services.newApi.database.backend="dsn" requires a database DSN.
              Set `local.services.newApi.database.dsn`, or provide `SQL_DSN`
              through `local.services.newApi.environmentFile` or `local.services.newApi.extraEnvironment`.
            '';
          }
          {
            assertion = !usesPostgres || cfg.postgres.user != "";
            message = "local.services.newApi.postgres.user must be non-empty when PostgreSQL is enabled.";
          }
          {
            assertion = !usesPostgres || cfg.postgres.database != "";
            message = "local.services.newApi.postgres.database must be non-empty when PostgreSQL is enabled.";
          }
        ];
      };
    };
}
