{
  flake.modules.nixos.mcpMemoryService =
    {
      config,
      lib,
      ...
    }:
    let
      cfg = config.local.services.mcpMemoryService;
      runtimeHome = cfg.dataDir;
      runtimeCacheDir = "${cfg.dataDir}/.cache";
      sqlitePath = "${cfg.dataDir}/sqlite_vec.db";
      storageBackend = "sqlite_vec";
      baseEnvironment = {
        HOME = runtimeHome;
        XDG_CACHE_HOME = runtimeCacheDir;
        HF_HOME = "${runtimeCacheDir}/huggingface";
        TRANSFORMERS_CACHE = "${runtimeCacheDir}/huggingface/transformers";
        SENTENCE_TRANSFORMERS_HOME = "${runtimeCacheDir}/torch/sentence_transformers";
        TORCH_HOME = "${runtimeCacheDir}/torch";
        MCP_MEMORY_BASE_DIR = cfg.dataDir;
        MCP_MEMORY_SQLITE_PATH = sqlitePath;
        MCP_MEMORY_USE_ONNX = if cfg.useOnnx then "true" else "false";
        MCP_MEMORY_OFFLINE = if cfg.offline then "true" else "false";
        MCP_MEMORY_STORAGE_BACKEND = storageBackend;
        MCP_ALLOW_ANONYMOUS_ACCESS = if cfg.allowAnonymousAccess then "true" else "false";
        MCP_MDNS_ENABLED = if cfg.enableMdns then "true" else "false";
        MCP_CONSOLIDATION_ENABLED = if cfg.enableConsolidation then "true" else "false";
        MCP_OAUTH_ENABLED = if cfg.enableOauth then "true" else "false";
        MCP_EMBEDDING_MODEL = cfg.embeddingModel;
      } // cfg.extraEnvironment;
      baseServiceEnvironment = baseEnvironment // lib.optionalAttrs (cfg.apiKey != null) {
        MCP_API_KEY = cfg.apiKey;
      };
      dashboardEnvironment = baseServiceEnvironment // {
        MCP_HTTP_HOST = cfg.listenAddress;
        MCP_HTTP_PORT = toString cfg.port;
        MCP_SSE_HOST = cfg.listenAddress;
        MCP_SSE_PORT = toString cfg.remotePort;
        MCP_STREAMABLE_HTTP_MODE = "0";
        MCP_SSE_MODE = "0";
      };
      remoteEnvironment = baseServiceEnvironment // {
        MCP_HTTP_HOST = cfg.listenAddress;
        MCP_HTTP_PORT = toString cfg.port;
        MCP_SSE_HOST = cfg.remoteListenAddress;
        MCP_SSE_PORT = toString cfg.remotePort;
        MCP_STREAMABLE_HTTP_MODE = if cfg.streamableHttp then "1" else "0";
        MCP_SSE_MODE = if cfg.sse then "1" else "0";
      };
    in
    {
      config = lib.mkIf cfg.enable {
        systemd.services =
          lib.optionalAttrs cfg.enableDashboard {
            mcp-memory-service-dashboard = {
              environment = dashboardEnvironment;
            };
          }
          // lib.optionalAttrs (cfg.streamableHttp || cfg.sse) {
            mcp-memory-service-mcp = {
              environment = remoteEnvironment;
            };
          };
      };
    };
}
