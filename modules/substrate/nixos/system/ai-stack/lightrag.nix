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
        local.services.lightrag = {
          enable = true;
          dataDir = "/opt/ai/lightrag";
          inputDir = "/opt/ai/lightrag/input";
          logDir = "/opt/ai/lightrag/log";
          listenAddress = "127.0.0.1";
          port = 9621;
          workspace = cfg.workspace;
          maxAsync = 4;
          maxParallelInsert = 2;
          environmentFile = config.vaultix.secrets.lightrag.path;
          llm = {
            binding = "openai";
            model = "MiniMax-M2.7";
            bindingHost = "https://api.${domain}/v1";
          };
          embedding = {
            binding = "openai";
            model = "BAAI/bge-m3";
            bindingHost = "https://api.${domain}/v1";
            dimension = 1024;
          };
          rerank = {
            binding = "cohere";
            model = "BAAI/bge-reranker-v2-m3";
            bindingHost = "https://api.${domain}/v1/rerank";
            byDefault = true;
            minScore = 0.0;
          };
          storage = {
            kv.backend = "PGKVStorage";
            docStatus.backend = "PGDocStatusStorage";
            graph.backend = "Neo4JStorage";
            vector.backend = "qdrant";
          };
          postgres = {
            host = "/run/postgresql";
            user = "lightrag";
            password = "";
            database = "lightrag";
            workspace = cfg.workspace;
            enableVector = false;
          };
          qdrant = {
            url = "http://127.0.0.1:6333";
            workspace = cfg.workspace;
          };
          neo4j = {
            uri = "neo4j://127.0.0.1:7687";
            username = "neo4j";
            database = "neo4j";
            workspace = cfg.workspace;
          };
          nginx = {
            enable = true;
            domain = "lightrag.${domain}";
          };
        };
      };
    };
}
