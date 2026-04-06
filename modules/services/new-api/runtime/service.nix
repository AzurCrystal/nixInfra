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
        effectiveLogDir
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
          "d '${effectiveLogDir}' 0750 ${cfg.user} ${cfg.group} -"
        ];

        systemd.services.new-api = {
          description = "New API service";
          wantedBy = [ "multi-user.target" ];
          after = [ "network-online.target" ] ++ lib.optionals usesLocalPostgres localPostgresDependencies;
          wants = [ "network-online.target" ];
          requires = lib.optionals usesLocalPostgres localPostgresDependencies;
          restartTriggers = [ cfg.package ];

          serviceConfig =
            {
              Type = "simple";
              ExecStart = lib.escapeShellArgs (
                [
                  (lib.getExe cfg.package)
                  "--port"
                  (toString cfg.port)
                  "--log-dir"
                  effectiveLogDir
                ]
                ++ cfg.extraArgs
              );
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
