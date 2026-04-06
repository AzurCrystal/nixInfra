{
  inputs,
  lib,
  ...
}:
{
  flake.modules.nixos.aiStack =
    { ... }:
    {
      imports = with inputs.self.modules.nixos; [
        newApi
        mcpMemoryService
        lightrag
        mcpKnowledgeLifecycle
      ];

      options.local.aiStack = with lib; {
        enable = mkEnableOption "repository-local AI platform defaults";

        newApiSecretFile = mkOption {
          type = types.nullOr types.path;
          default = null;
          description = "Optional Vaultix secret file used as New API's environment file.";
        };

        mcpMemorySecretFile = mkOption {
          type = types.nullOr types.path;
          default = null;
          description = "Optional Vaultix secret file used as mcp-memory-service environment file.";
        };

        lightragSecretFile = mkOption {
          type = types.nullOr types.path;
          default = null;
          description = "Optional Vaultix secret file used as LightRAG environment file.";
        };

        workspace = mkOption {
          type = types.str;
          default = "azurcrystal";
          description = "Repository-local default workspace used by the AI platform services.";
        };

        qdrant = {
          enable = mkEnableOption "repo-local Qdrant instance used by the AI platform";
        };

        knowledgeLifecycle = {
          enable = mkEnableOption "repository-local mcp-knowledge-lifecycle facade";

          port = mkOption {
            type = types.port;
            default = 3010;
            description = "Port used by the local mcp-knowledge-lifecycle HTTP listener.";
          };

          dataDir = mkOption {
            type = types.str;
            default = "/opt/ai/knowledge-lifecycle";
            description = "Working directory used by the lifecycle facade for runtime state.";
          };

          knowledgeRoot = mkOption {
            type = types.str;
            default = "/opt/ai/shared-knowledge";
            description = "Shared truth-layer root consumed by the lifecycle facade.";
          };

          domain = mkOption {
            type = types.nullOr types.str;
            default = null;
            description = "Optional lifecycle facade domain. Defaults to `knowledge.<primaryDomain>`.";
          };
        };
      };
    };
}
