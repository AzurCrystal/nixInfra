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
      domain = config.local.infra.primaryDomain;
    in
    {
      config = lib.mkIf (cfg.enable && cfg.knowledgeLifecycle.enable) {
        local.services.mcpKnowledgeLifecycle = {
          enable = true;
          host = "127.0.0.1";
          port = cfg.knowledgeLifecycle.port;
          dataDir = cfg.knowledgeLifecycle.dataDir;
          knowledgeRoot = cfg.knowledgeLifecycle.knowledgeRoot;
          startupPreflightMode = "strict";
          environment = {
            MEMORY_BACKEND_MODE = "mcp";
            KNOWLEDGE_BACKEND_MODE = "http";
            MEMORY_MCP_URL = "http://127.0.0.1:${toString config.local.services.mcpMemoryService.remotePort}/mcp";
            KNOWLEDGE_REST_BASE_URL = "http://127.0.0.1:${toString config.local.services.lightrag.port}";
          };
          memoryAuth.environmentFile = config.vaultix.secrets.mcp-memory-siliconflow.path;
          knowledgeAuth.environmentFile = config.vaultix.secrets.lightrag.path;
          nginx = {
            enable = true;
            domain =
              if cfg.knowledgeLifecycle.domain != null then
                cfg.knowledgeLifecycle.domain
              else
                "knowledge.${domain}";
          };
        };

        systemd.services."mcp-knowledge-lifecycle" = {
          after = lib.mkAfter [
            "mcp-memory-service-mcp.service"
            "lightrag.service"
          ];
          wants = lib.mkAfter [
            "mcp-memory-service-mcp.service"
            "lightrag.service"
          ];
        };
      };
    };
}
