{
  flake.modules.nixos.mcpMemoryService =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      cfg = config.local.services.mcpMemoryService;
      runtimeCacheDir = "${cfg.dataDir}/.cache";
      storageBackend = "sqlite_vec";
      onnxModelPath = "${runtimeCacheDir}/mcp_memory/onnx_models/${cfg.embeddingModel}";
      onnxSourcePath = cfg.onnxModelPackage;
      writePaths = [ cfg.dataDir ];
      mkService =
        {
          description,
          serviceFlag,
        }:
        {
          description = description;
          wantedBy = [ "multi-user.target" ];
          after = [ "network-online.target" ];
          wants = [ "network-online.target" ];
          restartTriggers = [ cfg.package cfg.onnxModelPackage ];

          preStart = lib.optionalString cfg.useOnnx ''
            set -eu
            if [ ! -f ${lib.escapeShellArg "${onnxModelPath}/onnx/model.onnx"} ]; then
              ${pkgs.coreutils}/bin/rm -rf ${lib.escapeShellArg onnxModelPath}
              ${pkgs.coreutils}/bin/install -d -m 0750 ${lib.escapeShellArg onnxModelPath}
              ${pkgs.coreutils}/bin/ln -s ${lib.escapeShellArg onnxSourcePath} ${lib.escapeShellArg onnxModelPath}/onnx
            fi
          '';

          serviceConfig = {
            Type = "simple";
            User = cfg.user;
            Group = cfg.group;
            WorkingDirectory = cfg.dataDir;
            ExecStart = "${lib.getExe cfg.package} server ${serviceFlag} --storage-backend ${storageBackend}";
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
        ];

        systemd.services =
          lib.optionalAttrs cfg.enableDashboard {
            mcp-memory-service-dashboard = mkService {
              description = "mcp-memory-service dashboard daemon";
              serviceFlag = "--http";
            };
          }
          // lib.optionalAttrs (cfg.streamableHttp || cfg.sse) {
            mcp-memory-service-mcp = mkService {
              description = "mcp-memory-service remote MCP daemon";
              serviceFlag = if cfg.streamableHttp then "--streamable-http" else "--sse";
            };
          };

        environment.systemPackages = [
          cfg.package
        ];
      };
    };
}
