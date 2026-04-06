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
      config = lib.mkIf cfg.enable {
        vaultix.secrets = {
          mcp-memory-siliconflow.file = cfg.mcpMemorySecretFile;
          lightrag.file = cfg.lightragSecretFile;
          "new-api".file = cfg.newApiSecretFile;
        };
      };
    };
}
