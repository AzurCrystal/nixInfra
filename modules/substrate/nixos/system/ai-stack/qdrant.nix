{ ... }:
{
  flake.modules.nixos.aiStack =
    {
      lib,
      config,
      ...
    }:
    let
      cfg = config.local.aiStack;
    in
    {
      config = lib.mkIf (cfg.enable && cfg.qdrant.enable) {
        users.groups.qdrant = { };

        users.users.qdrant = {
          isSystemUser = true;
          group = "qdrant";
        };

        systemd.tmpfiles.rules = [
          "d '/opt/ai/qdrant' 0750 qdrant qdrant -"
          "d '/opt/ai/qdrant/storage' 0750 qdrant qdrant -"
          "d '/opt/ai/qdrant/snapshots' 0750 qdrant qdrant -"
        ];

        systemd.services.qdrant.serviceConfig = {
          DynamicUser = lib.mkForce false;
          User = lib.mkForce "qdrant";
          Group = lib.mkForce "qdrant";
          WorkingDirectory = lib.mkForce "/opt/ai/qdrant";
        };

        services.qdrant = {
          enable = true;
          settings = {
            service = {
              host = "127.0.0.1";
              http_port = 6333;
              grpc_port = 6334;
            };
            storage = {
              storage_path = "/opt/ai/qdrant/storage";
              snapshots_path = "/opt/ai/qdrant/snapshots";
            };
          };
        };
      };
    };
}
