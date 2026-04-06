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
      config = lib.mkIf cfg.enable {
        local.services.mcpMemoryService = {
          enable = true;
          dataDir = "/opt/ai/memory";
          listenAddress = "127.0.0.1";
          port = 8001;
          remoteListenAddress = "127.0.0.1";
          remotePort = 8765;
          useOnnx = false;
          offline = false;
          embeddingModel = "BAAI/bge-m3";
          environmentFile = config.vaultix.secrets.mcp-memory-siliconflow.path;
          extraEnvironment = {
            MCP_EXTERNAL_EMBEDDING_URL = "https://api.siliconflow.cn/v1/embeddings";
            MCP_EXTERNAL_EMBEDDING_MODEL = "BAAI/bge-m3";
            MCP_CORS_ORIGINS = "https://memory.${domain}";
            MCP_MEMORY_SQLITE_PRAGMAS = "journal_mode=WAL,synchronous=NORMAL,busy_timeout=15000,cache_size=-65536,temp_store=MEMORY";
          };
          enableDashboard = true;
          streamableHttp = true;
          sse = false;
          enableOauth = false;
          allowAnonymousAccess = false;
          nginx = {
            enable = true;
            domain = "memory.${domain}";
          };
        };
      };
    };
}
