{
  flake.modules.nixos.lightrag =
    {
      config,
      lib,
      ...
    }:
    let
      cfg = config.local.services.lightrag;
      usesPostgres =
        builtins.elem cfg.storage.kv.backend [ "PGKVStorage" ]
        || builtins.elem cfg.storage.docStatus.backend [ "PGDocStatusStorage" ]
        || builtins.elem cfg.storage.graph.backend [ "PGGraphStorage" ]
        || builtins.elem cfg.storage.vector.backend [ "PGVectorStorage" ];
      usesLocalPostgres =
        usesPostgres
        && config.services.postgresql.enable
        && (
          cfg.postgres.host == "/run/postgresql"
          || cfg.postgres.host == "/var/run/postgresql"
          || cfg.postgres.host == "localhost"
        );
      localPostgresDependencies = [
        "postgresql.service"
        "postgresql-setup.service"
      ];
      writePaths = lib.unique [
        cfg.dataDir
        cfg.inputDir
        cfg.logDir
      ];
    in
    {
      config = lib.mkIf cfg.enable {
        users.groups = lib.mkIf cfg.createUser {
          ${cfg.group} = { };
        };

        users.users = lib.mkIf cfg.createUser {
          ${cfg.user} = {
            isSystemUser = true;
            group = cfg.group;
            home = cfg.dataDir;
            createHome = false;
          };
        };

        systemd.tmpfiles.rules = [
          "d '${cfg.dataDir}' 0750 ${cfg.user} ${cfg.group} -"
          "d '${cfg.inputDir}' 0750 ${cfg.user} ${cfg.group} -"
          "d '${cfg.logDir}' 0750 ${cfg.user} ${cfg.group} -"
        ];

        systemd.services.lightrag = {
          description = "LightRAG API server";
          wantedBy = [ "multi-user.target" ];
          after = [ "network-online.target" ] ++ lib.optionals usesLocalPostgres localPostgresDependencies;
          wants = [ "network-online.target" ];
          requires = lib.optionals usesLocalPostgres localPostgresDependencies;
          restartTriggers = [ cfg.package ];

          serviceConfig =
            {
              Type = "simple";
              ExecStart = ''
                ${lib.getExe cfg.package} \
                  --host ${lib.escapeShellArg cfg.listenAddress} \
                  --port ${toString cfg.port} \
                  --working-dir ${lib.escapeShellArg cfg.dataDir} \
                  --input-dir ${lib.escapeShellArg cfg.inputDir} \
                  --log-level ${lib.escapeShellArg cfg.logLevel}
              '';
              WorkingDirectory = cfg.dataDir;
              User = cfg.user;
              Group = cfg.group;
              Restart = "on-failure";
              RestartSec = 5;
              NoNewPrivileges = true;
              PrivateTmp = true;
              ProtectSystem = "strict";
              ProtectHome = true;
              ProtectControlGroups = true;
              ProtectKernelModules = true;
              ProtectKernelTunables = true;
              RestrictSUIDSGID = true;
              UMask = "0027";
              ReadWritePaths = writePaths;
            }
            // lib.optionalAttrs (cfg.environmentFile != null) {
              EnvironmentFile = cfg.environmentFile;
            };
        };

        environment.systemPackages = [ cfg.package ];
      };
    };
}
