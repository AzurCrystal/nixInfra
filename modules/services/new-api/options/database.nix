{ ... }:
{
  flake.modules.nixos.newApi =
    { lib, ... }:
    {
      options.local.services.newApi = with lib; {
        database = mkOption {
          default = { };
          description = ''
            Database backend selection for New API.
            PostgreSQL is modeled as a first-class option set through `local.services.newApi.postgres`.
            For other DSN-driven backends, use `backend = "dsn"` together with `database.dsn`
            or provide `SQL_DSN` via `environmentFile` / `extraEnvironment`.
          '';
          type = types.submodule {
            options = {
              backend = mkOption {
                type = types.enum [
                  "sqlite"
                  "postgres"
                  "postgresql"
                  "dsn"
                ];
                default = "sqlite";
                description = "Primary database backend used by New API.";
              };

              dsn = mkOption {
                type = types.nullOr types.str;
                default = null;
                description = ''
                  Optional manual `SQL_DSN` used when `local.services.newApi.database.backend = "dsn"`.
                  This is useful for MySQL or custom PostgreSQL DSNs that you prefer to manage directly.
                '';
              };
            };
          };
        };

        sqlitePath = mkOption {
          type = types.nullOr types.str;
          default = null;
          description = ''
            Optional override for `SQLITE_PATH`.
            Defaults to `<dataDir>/one-api.db?_busy_timeout=30000`.
          '';
        };

        postgres = mkOption {
          default = { };
          description = "Structured PostgreSQL connection options used when `database.backend` is PostgreSQL.";
          type = types.submodule {
            options = {
              host = mkOption {
                type = types.str;
                default = "/run/postgresql";
                description = ''
                  PostgreSQL host or Unix socket directory.
                  Use `/run/postgresql` for the local NixOS PostgreSQL service.
                '';
              };

              port = mkOption {
                type = types.port;
                default = 5432;
                description = "PostgreSQL port used in the generated `SQL_DSN`.";
              };

              user = mkOption {
                type = types.str;
                default = "new-api";
                description = "PostgreSQL username used in the generated `SQL_DSN`.";
              };

              password = mkOption {
                type = types.nullOr types.str;
                default = null;
                description = ''
                  Optional PostgreSQL password embedded into the generated `SQL_DSN`.
                  For secrets, prefer peer auth on local sockets or a manual `SQL_DSN`
                  provided through `environmentFile`.
                '';
              };

              database = mkOption {
                type = types.str;
                default = "new-api";
                description = "PostgreSQL database name used in the generated `SQL_DSN`.";
              };

              sslmode = mkOption {
                type = types.nullOr types.str;
                default = null;
                description = "Optional PostgreSQL `sslmode` query parameter.";
              };

              extraConnectionParameters = mkOption {
                type = types.attrsOf types.str;
                default = { };
                description = "Additional PostgreSQL connection parameters appended to the generated `SQL_DSN`.";
              };
            };
          };
        };
      };
    };
}
