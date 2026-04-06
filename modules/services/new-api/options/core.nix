{ inputs, ... }:
{
  flake.modules.nixos.newApi =
    {
      lib,
      pkgs,
      ...
    }:
    let
      defaultPackage = inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.new-api;
    in
    {
      options.local.services.newApi = with lib; {
        enable = mkEnableOption "New API";

        package = mkOption {
          type = types.package;
          default = defaultPackage;
          defaultText = literalExpression "inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.new-api";
          description = "The New API package to run.";
        };

        user = mkOption {
          type = types.str;
          default = "new-api";
          description = "System user used to run the New API service.";
        };

        group = mkOption {
          type = types.str;
          default = "new-api";
          description = "System group used to run the New API service.";
        };

        createUser = mkOption {
          type = types.bool;
          default = true;
          description = "Whether to create the system user and group automatically.";
        };

        dataDir = mkOption {
          type = types.str;
          default = "/var/lib/new-api";
          description = ''
            Working directory for New API runtime state.
            When no explicit database DSN is provided, the default SQLite database
            is stored under this directory.
          '';
        };

        logDir = mkOption {
          type = types.nullOr types.str;
          default = null;
          description = "Directory used for New API log files. Defaults to `<dataDir>/logs`.";
        };

        port = mkOption {
          type = types.port;
          default = 3000;
          description = ''
            HTTP port used by New API.
            Upstream currently only exposes a port flag and listens on all interfaces,
            so direct exposure is mainly controlled by the firewall or a reverse proxy.
          '';
        };

        openFirewall = mkOption {
          type = types.bool;
          default = false;
          description = "Open the New API HTTP port in the firewall.";
        };

        frontendBaseUrl = mkOption {
          type = types.nullOr types.str;
          default = null;
          description = "Optional value for `FRONTEND_BASE_URL`.";
        };

        serverAddress = mkOption {
          type = types.nullOr types.str;
          default = null;
          description = ''
            Optional value for `SERVER_ADDRESS`.
            This is used by upstream as the default public site URL for links,
            callbacks, and UI displays when the database option `ServerAddress`
            has not been set explicitly.
          '';
        };

        environmentFile = mkOption {
          type = types.nullOr types.path;
          default = null;
          description = ''
            Optional systemd environment file for secrets and runtime settings such as
            `SESSION_SECRET`, `SQL_DSN`, `LOG_SQL_DSN`, and `REDIS_CONN_STRING`.
          '';
        };

        extraEnvironment = mkOption {
          type = types.attrsOf types.str;
          default = { };
          description = "Extra environment variables passed to the New API service.";
        };

        extraArgs = mkOption {
          type = types.listOf types.str;
          default = [ ];
          description = "Additional command-line arguments appended to `new-api`.";
        };
      };
    };
}
