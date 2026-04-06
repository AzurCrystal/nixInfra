{
  flake.modules.nixos.lightrag =
    { inputs, lib, pkgs, ... }:
    let
      defaultPackage = inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.lightrag;
    in
    {
      options.local.services.lightrag = with lib; {
        enable = mkEnableOption "LightRAG API server";

        package = mkOption {
          type = types.package;
          default = defaultPackage;
          defaultText = literalExpression "inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.lightrag";
          description = "The base LightRAG package to run.";
        };

        user = mkOption {
          type = types.str;
          default = "lightrag";
          description = "System user used to run the LightRAG service.";
        };

        group = mkOption {
          type = types.str;
          default = "lightrag";
          description = "System group used to run the LightRAG service.";
        };

        createUser = mkOption {
          type = types.bool;
          default = true;
          description = "Whether to create the system user and group automatically.";
        };

        dataDir = mkOption {
          type = types.str;
          default = "/opt/ai/lightrag";
          description = "Working directory used by LightRAG for persistent data.";
        };

        inputDir = mkOption {
          type = types.str;
          default = "/opt/ai/lightrag/input";
          description = "Directory from which the web UI and API ingest documents by default.";
        };

        logDir = mkOption {
          type = types.str;
          default = "/opt/ai/lightrag/log";
          description = "Directory used for LightRAG log files.";
        };

        listenAddress = mkOption {
          type = types.str;
          default = "127.0.0.1";
          description = "Address for the LightRAG HTTP server to listen on.";
        };

        port = mkOption {
          type = types.port;
          default = 9621;
          description = "Port for the LightRAG HTTP server.";
        };

        openFirewall = mkOption {
          type = types.bool;
          default = false;
          description = "Open the configured LightRAG HTTP port in the firewall.";
        };

        logLevel = mkOption {
          type = types.enum [
            "DEBUG"
            "INFO"
            "WARNING"
            "ERROR"
            "CRITICAL"
          ];
          default = "INFO";
          description = "Logging level passed to LightRAG.";
        };

        workspace = mkOption {
          type = types.str;
          default = "";
          description = "Default LightRAG workspace used for storage isolation.";
        };

        maxAsync = mkOption {
          type = types.int;
          default = 4;
          description = "Maximum concurrent async operations used by LightRAG.";
        };

        maxParallelInsert = mkOption {
          type = types.int;
          default = 2;
          description = "Maximum number of documents LightRAG indexes in parallel.";
        };

        maxGraphNodes = mkOption {
          type = types.int;
          default = 1000;
          description = "Maximum graph nodes returned by LightRAG graph operations.";
        };

        apiKey = mkOption {
          type = types.nullOr types.str;
          default = null;
          description = "Optional API key accepted by LightRAG via `LIGHTRAG_API_KEY`.";
        };

        enableAuth = mkOption {
          type = types.bool;
          default = false;
          description = "Enable JWT account-based authentication for the web UI and API.";
        };

        authAccounts = mkOption {
          type = types.str;
          default = "";
          description = "`AUTH_ACCOUNTS` value consumed by LightRAG when JWT auth is enabled.";
        };

        tokenSecret = mkOption {
          type = types.nullOr types.str;
          default = null;
          description = ''
            JWT signing secret used by LightRAG when auth is enabled.
            When unset, provide `TOKEN_SECRET` through `environmentFile`.
          '';
        };

        tokenExpireHours = mkOption {
          type = types.float;
          default = 48;
          description = "JWT expiration time in hours for regular accounts.";
        };

        guestTokenExpireHours = mkOption {
          type = types.float;
          default = 24;
          description = "JWT expiration time in hours for guest accounts.";
        };

        jwtAlgorithm = mkOption {
          type = types.str;
          default = "HS256";
          description = "JWT signing algorithm exposed to LightRAG.";
        };

        environmentFile = mkOption {
          type = types.nullOr types.path;
          default = null;
          description = "Optional systemd EnvironmentFile for secrets such as API keys.";
        };

        extraEnvironment = mkOption {
          type = types.attrsOf types.str;
          default = { };
          description = "Additional environment variables passed to the LightRAG service.";
        };
      };
    };
}
