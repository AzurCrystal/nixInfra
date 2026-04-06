{
  flake.modules.nixos.mcpMemoryService =
    {
      config,
      lib,
      ...
    }:
    let
      cfg = config.local.services.mcpMemoryService;
    in
    {
      config = lib.mkIf cfg.enable {
        assertions = [
          {
            assertion = lib.hasPrefix "/" cfg.dataDir;
            message = "local.services.mcpMemoryService.dataDir must be an absolute path.";
          }
          {
            assertion = !cfg.nginx.enable || cfg.nginx.domain != null;
            message = "local.services.mcpMemoryService.nginx.enable=true requires local.services.mcpMemoryService.nginx.domain.";
          }
          {
            assertion = !(cfg.streamableHttp && cfg.sse);
            message = "local.services.mcpMemoryService: streamableHttp and sse cannot both be enabled.";
          }
          {
            assertion = !cfg.enableOauth || cfg.streamableHttp;
            message = "local.services.mcpMemoryService: OAuth only applies to streamable HTTP mode.";
          }
          {
            assertion = !cfg.useOnnx || cfg.embeddingModel == "all-MiniLM-L6-v2";
            message = "local.services.mcpMemoryService.embeddingModel must be all-MiniLM-L6-v2 when useOnnx=true.";
          }
          {
            assertion = cfg.enableDashboard || cfg.streamableHttp || cfg.sse;
            message = "local.services.mcpMemoryService: at least one of enableDashboard, streamableHttp, or sse must be enabled.";
          }
          {
            assertion =
              !(cfg.streamableHttp || cfg.sse)
              || cfg.remotePort != cfg.port
              || cfg.remoteListenAddress != cfg.listenAddress;
            message = "local.services.mcpMemoryService: dashboard and remote MCP transport cannot share the same listen address and port.";
          }
        ];
      };
    };
}
