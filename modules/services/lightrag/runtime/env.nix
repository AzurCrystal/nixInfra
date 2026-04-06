{
  flake.modules.nixos.lightrag =
    {
      config,
      lib,
      ...
    }:
    let
      cfg = config.local.services.lightrag;
      baseEnvironment =
        {
          HOME = cfg.dataDir;
          WORKING_DIR = cfg.dataDir;
          INPUT_DIR = cfg.inputDir;
          HOST = cfg.listenAddress;
          PORT = toString cfg.port;
          LOG_DIR = cfg.logDir;
          LOG_LEVEL = cfg.logLevel;
          MAX_ASYNC = toString cfg.maxAsync;
          MAX_PARALLEL_INSERT = toString cfg.maxParallelInsert;
          MAX_GRAPH_NODES = toString cfg.maxGraphNodes;
          WORKSPACE = cfg.workspace;
          LIGHTRAG_KV_STORAGE = cfg.storage.kv.backend;
          LIGHTRAG_DOC_STATUS_STORAGE = cfg.storage.docStatus.backend;
          LIGHTRAG_GRAPH_STORAGE = cfg.storage.graph.backend;
          LIGHTRAG_VECTOR_STORAGE =
            if cfg.storage.vector.backend == "qdrant" then
              "QdrantVectorDBStorage"
            else
              cfg.storage.vector.backend;
          LLM_BINDING = cfg.llm.binding;
          EMBEDDING_BINDING = cfg.embedding.binding;
        }
        // lib.optionalAttrs (cfg.llm.bindingHost != null) {
          LLM_BINDING_HOST = cfg.llm.bindingHost;
        }
        // lib.optionalAttrs (cfg.llm.model != null) {
          LLM_MODEL = cfg.llm.model;
        }
        // lib.optionalAttrs (cfg.llm.apiKey != null) {
          LLM_BINDING_API_KEY = cfg.llm.apiKey;
        }
        // lib.optionalAttrs (cfg.embedding.bindingHost != null) {
          EMBEDDING_BINDING_HOST = cfg.embedding.bindingHost;
        }
        // lib.optionalAttrs (cfg.embedding.model != null) {
          EMBEDDING_MODEL = cfg.embedding.model;
        }
        // lib.optionalAttrs (cfg.embedding.dimension != null) {
          EMBEDDING_DIM = toString cfg.embedding.dimension;
        }
        // lib.optionalAttrs (cfg.embedding.apiKey != null) {
          EMBEDDING_BINDING_API_KEY = cfg.embedding.apiKey;
        }
        // lib.optionalAttrs (cfg.rerank.binding != "null") {
          RERANK_BINDING = cfg.rerank.binding;
          RERANK_BY_DEFAULT = lib.boolToString cfg.rerank.byDefault;
          MIN_RERANK_SCORE = toString cfg.rerank.minScore;
        }
        // lib.optionalAttrs (cfg.rerank.binding != "null" && cfg.rerank.model != null) {
          RERANK_MODEL = cfg.rerank.model;
        }
        // lib.optionalAttrs (cfg.rerank.binding != "null" && cfg.rerank.bindingHost != null) {
          RERANK_BINDING_HOST = cfg.rerank.bindingHost;
        }
        // lib.optionalAttrs (cfg.rerank.binding != "null" && cfg.rerank.apiKey != null) {
          RERANK_BINDING_API_KEY = cfg.rerank.apiKey;
        }
        // lib.optionalAttrs (cfg.rerank.binding == "cohere") {
          RERANK_ENABLE_CHUNKING = lib.boolToString cfg.rerank.enableChunking;
          RERANK_MAX_TOKENS_PER_DOC = toString cfg.rerank.maxTokensPerDoc;
        }
        // lib.optionalAttrs (cfg.apiKey != null) {
          LIGHTRAG_API_KEY = cfg.apiKey;
        }
        // lib.optionalAttrs cfg.enableAuth {
          AUTH_ACCOUNTS = cfg.authAccounts;
          TOKEN_EXPIRE_HOURS = toString cfg.tokenExpireHours;
          GUEST_TOKEN_EXPIRE_HOURS = toString cfg.guestTokenExpireHours;
          JWT_ALGORITHM = cfg.jwtAlgorithm;
        }
        // lib.optionalAttrs (cfg.enableAuth && cfg.tokenSecret != null) {
          TOKEN_SECRET = cfg.tokenSecret;
        }
        // lib.optionalAttrs (cfg.storage.vector.backend == "qdrant") {
          QDRANT_URL = cfg.qdrant.url;
          QDRANT_WORKSPACE = cfg.qdrant.workspace;
        }
        // lib.optionalAttrs (cfg.storage.vector.backend == "qdrant" && cfg.qdrant.apiKey != null) {
          QDRANT_API_KEY = cfg.qdrant.apiKey;
        }
        // lib.optionalAttrs (
          builtins.elem cfg.storage.kv.backend [ "PGKVStorage" ]
          || builtins.elem cfg.storage.docStatus.backend [ "PGDocStatusStorage" ]
          || builtins.elem cfg.storage.graph.backend [ "PGGraphStorage" ]
          || builtins.elem cfg.storage.vector.backend [ "PGVectorStorage" ]
        ) {
          POSTGRES_HOST = cfg.postgres.host;
          POSTGRES_PORT = toString cfg.postgres.port;
          POSTGRES_USER = cfg.postgres.user;
          POSTGRES_PASSWORD = cfg.postgres.password;
          POSTGRES_DATABASE = cfg.postgres.database;
          POSTGRES_MAX_CONNECTIONS = toString cfg.postgres.maxConnections;
          POSTGRES_ENABLE_VECTOR = lib.boolToString cfg.postgres.enableVector;
        }
        // lib.optionalAttrs (
          (
            builtins.elem cfg.storage.kv.backend [ "PGKVStorage" ]
            || builtins.elem cfg.storage.docStatus.backend [ "PGDocStatusStorage" ]
            || builtins.elem cfg.storage.graph.backend [ "PGGraphStorage" ]
            || builtins.elem cfg.storage.vector.backend [ "PGVectorStorage" ]
          )
          && cfg.postgres.workspace != null
        ) {
          POSTGRES_WORKSPACE = cfg.postgres.workspace;
        }
        // lib.optionalAttrs (cfg.storage.graph.backend == "Neo4JStorage") {
          NEO4J_URI = cfg.neo4j.uri;
          NEO4J_USERNAME = cfg.neo4j.username;
        }
        // lib.optionalAttrs (cfg.storage.graph.backend == "Neo4JStorage" && cfg.neo4j.password != null) {
          NEO4J_PASSWORD = cfg.neo4j.password;
        }
        // lib.optionalAttrs (cfg.storage.graph.backend == "Neo4JStorage" && cfg.neo4j.database != null) {
          NEO4J_DATABASE = cfg.neo4j.database;
        }
        // lib.optionalAttrs (cfg.storage.graph.backend == "Neo4JStorage" && cfg.neo4j.workspace != null) {
          NEO4J_WORKSPACE = cfg.neo4j.workspace;
        }
        // cfg.extraEnvironment;
    in
    {
      config = lib.mkIf cfg.enable {
        systemd.services.lightrag.environment = baseEnvironment;
      };
    };
}
