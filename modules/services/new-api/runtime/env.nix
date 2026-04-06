{
  flake.modules.nixos.newApi =
    {
      config,
      lib,
      ...
    }:
    let
      cfg = config.local.services.newApi;
      effectiveSqlitePath =
        if cfg.sqlitePath != null then cfg.sqlitePath else "${cfg.dataDir}/one-api.db?_busy_timeout=30000";
      usesPostgres = builtins.elem cfg.database.backend [
        "postgres"
        "postgresql"
      ];
      postgresQueryParameters =
        [
          {
            name = "host";
            value = cfg.postgres.host;
          }
          {
            name = "port";
            value = toString cfg.postgres.port;
          }
          {
            name = "user";
            value = cfg.postgres.user;
          }
        ]
        ++ lib.optionals (cfg.postgres.password != null) [
          {
            name = "password";
            value = cfg.postgres.password;
          }
        ]
        ++ lib.optionals (cfg.postgres.sslmode != null) [
          {
            name = "sslmode";
            value = cfg.postgres.sslmode;
          }
        ]
        ++ lib.mapAttrsToList (name: value: {
          inherit name value;
        }) cfg.postgres.extraConnectionParameters;
      postgresQueryString =
        lib.concatMapStringsSep "&" (param: "${lib.escapeURL param.name}=${lib.escapeURL param.value}") postgresQueryParameters;
      generatedSqlDsn = "postgresql:///${lib.escapeURL cfg.postgres.database}?${postgresQueryString}";
      effectiveSqlDsn =
        if usesPostgres then
          generatedSqlDsn
        else if cfg.database.backend == "dsn" then
          cfg.database.dsn
        else
          null;
      escapeSystemdEnvironment = lib.mapAttrs (_: value: lib.replaceStrings [ "%" ] [ "%%" ] value);
      baseEnvironment =
        {
          HOME = cfg.dataDir;
        }
        // lib.optionalAttrs (cfg.database.backend == "sqlite") {
          SQLITE_PATH = effectiveSqlitePath;
        }
        // lib.optionalAttrs (effectiveSqlDsn != null) {
          SQL_DSN = effectiveSqlDsn;
        }
        // lib.optionalAttrs (config.time.timeZone != null) {
          TZ = config.time.timeZone;
        }
        // lib.optionalAttrs (cfg.serverAddress != null) {
          SERVER_ADDRESS = cfg.serverAddress;
        }
        // lib.optionalAttrs (cfg.frontendBaseUrl != null) {
          FRONTEND_BASE_URL = cfg.frontendBaseUrl;
        }
        // cfg.extraEnvironment;
      serviceEnvironment = escapeSystemdEnvironment baseEnvironment;
    in
    {
      config = lib.mkIf cfg.enable {
        warnings = lib.optional (
          cfg.environmentFile == null && !(cfg.extraEnvironment ? SESSION_SECRET)
        ) ''
          local.services.newApi: SESSION_SECRET is not set through environmentFile or extraEnvironment.
          Upstream will generate a random session secret on each start, which causes sessions to rotate after restarts.
        '';

        systemd.services.new-api.environment = serviceEnvironment;
      };
    };
}
