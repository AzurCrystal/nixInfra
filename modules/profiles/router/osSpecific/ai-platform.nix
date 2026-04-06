{ ... }:
{
  flake.modules.nixos.router =
    { ... }:
    {
      local.aiStack = {
        enable = true;
        workspace = "azurcrystal";
        newApiSecretFile = ../../../../private/secrets/router/new-api.age;
        mcpMemorySecretFile = ../../../../private/secrets/router/mcp-memory-siliconflow.age;
        lightragSecretFile = ../../../../private/secrets/router/lightrag.age;
        knowledgeLifecycle = {
          enable = true;
          dataDir = "/opt/ai/knowledge-lifecycle";
          knowledgeRoot = "/opt/ai/shared-knowledge";
        };
        qdrant.enable = true;
      };
    };
}
