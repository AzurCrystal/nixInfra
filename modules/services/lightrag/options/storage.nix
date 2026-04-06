{
  flake.modules.nixos.lightrag =
    { config, lib, ... }:
    let
      cfg = config.local.services.lightrag;
    in
    {
      options.local.services.lightrag = with lib; {
        storage = mkOption {
          default = { };
          description = "LightRAG storage backend selection.";
          type = types.submodule {
            options = {
              kv.backend = mkOption {
                type = types.str;
                default = "JsonKVStorage";
                description = "Storage backend name for key-value data.";
              };

              docStatus.backend = mkOption {
                type = types.str;
                default = "JsonDocStatusStorage";
                description = "Storage backend name for document status data.";
              };

              graph.backend = mkOption {
                type = types.str;
                default = "NetworkXStorage";
                description = "Storage backend name for graph data.";
              };

              vector.backend = mkOption {
                type = types.enum [
                  "NanoVectorDBStorage"
                  "QdrantVectorDBStorage"
                  "qdrant"
                ];
                default = "NanoVectorDBStorage";
                apply = value:
                  if value == "qdrant" then
                    "qdrant"
                  else
                    value;
                description = "Vector storage backend. Use `qdrant` to enable Qdrant-specific runtime wiring.";
              };
            };
          };
        };

        qdrant = mkOption {
          default = { };
          description = "Qdrant runtime settings used when vector storage is set to qdrant.";
          type = types.submodule {
            options = {
              url = mkOption {
                type = types.nullOr types.str;
                default = null;
                description = "Qdrant endpoint URL exposed as `QDRANT_URL`.";
              };

              apiKey = mkOption {
                type = types.nullOr types.str;
                default = null;
                description = "Optional Qdrant API key exposed as `QDRANT_API_KEY`.";
              };

              workspace = mkOption {
                type = types.str;
                default = "default";
                description = "Qdrant workspace override exposed as `QDRANT_WORKSPACE`.";
              };
            };
          };
        };

        neo4j = mkOption {
          default = { };
          description = "Neo4j runtime settings used when graph storage is set to Neo4JStorage.";
          type = types.submodule {
            options = {
              uri = mkOption {
                type = types.nullOr types.str;
                default = null;
                description = "Neo4j endpoint URI exposed as `NEO4J_URI`.";
              };

              username = mkOption {
                type = types.str;
                default = "neo4j";
                description = "Neo4j username exposed as `NEO4J_USERNAME`.";
              };

              password = mkOption {
                type = types.nullOr types.str;
                default = null;
                description = "Neo4j password exposed as `NEO4J_PASSWORD`.";
              };

              database = mkOption {
                type = types.nullOr types.str;
                default = null;
                description = "Optional Neo4j database override exposed as `NEO4J_DATABASE`.";
              };

              workspace = mkOption {
                type = types.nullOr types.str;
                default = null;
                description = "Optional Neo4j workspace override exposed as `NEO4J_WORKSPACE`.";
              };
            };
          };
        };

        postgres = mkOption {
          default = { };
          description = "PostgreSQL runtime settings used when any LightRAG storage backend is PostgreSQL-based.";
          type = types.submodule {
            options = {
              host = mkOption {
                type = types.str;
                default = "/run/postgresql";
                description = "PostgreSQL host or unix-socket directory exposed as `POSTGRES_HOST`.";
              };

              port = mkOption {
                type = types.port;
                default = 5432;
                description = "PostgreSQL port exposed as `POSTGRES_PORT`.";
              };

              user = mkOption {
                type = types.str;
                default = cfg.user;
                description = "PostgreSQL role exposed as `POSTGRES_USER`.";
              };

              password = mkOption {
                type = types.str;
                default = "";
                description = "PostgreSQL password exposed as `POSTGRES_PASSWORD`. Use an empty string for local peer-auth setups.";
              };

              database = mkOption {
                type = types.str;
                default = cfg.user;
                description = "PostgreSQL database name exposed as `POSTGRES_DATABASE`.";
              };

              workspace = mkOption {
                type = types.nullOr types.str;
                default = null;
                description = "Optional PostgreSQL workspace override exposed as `POSTGRES_WORKSPACE`.";
              };

              maxConnections = mkOption {
                type = types.int;
                default = 12;
                description = "Maximum PostgreSQL pool size exposed as `POSTGRES_MAX_CONNECTIONS`.";
              };

              enableVector = mkOption {
                type = types.bool;
                default = false;
                description = "Whether LightRAG should bootstrap pgvector extension support for PostgreSQL storage.";
              };
            };
          };
        };
      };
    };
}
