{
  flake.modules.nixos.lightrag =
    { lib, ... }:
    {
      options.local.services.lightrag = with lib; {
        llm = mkOption {
          default = { };
          description = "LLM binding settings passed to LightRAG.";
          type = types.submodule {
            options = {
              binding = mkOption {
                type = types.enum [
                  "ollama"
                  "openai"
                  "openai-ollama"
                  "azure_openai"
                  "aws_bedrock"
                  "gemini"
                  "lollms"
                ];
                default = "openai";
                description = "LightRAG LLM binding backend.";
              };

              bindingHost = mkOption {
                type = types.nullOr types.str;
                default = null;
                description = "Optional `LLM_BINDING_HOST` override.";
              };

              model = mkOption {
                type = types.nullOr types.str;
                default = null;
                description = "Optional `LLM_MODEL` override.";
              };

              apiKey = mkOption {
                type = types.nullOr types.str;
                default = null;
                description = "Optional `LLM_BINDING_API_KEY` value.";
              };
            };
          };
        };

        embedding = mkOption {
          default = { };
          description = "Embedding binding settings passed to LightRAG.";
          type = types.submodule {
            options = {
              binding = mkOption {
                type = types.enum [
                  "ollama"
                  "openai"
                  "azure_openai"
                  "aws_bedrock"
                  "jina"
                  "gemini"
                  "lollms"
                ];
                default = "openai";
                description = "LightRAG embedding binding backend.";
              };

              bindingHost = mkOption {
                type = types.nullOr types.str;
                default = null;
                description = "Optional `EMBEDDING_BINDING_HOST` override.";
              };

              model = mkOption {
                type = types.nullOr types.str;
                default = null;
                description = "Optional `EMBEDDING_MODEL` override.";
              };

              dimension = mkOption {
                type = types.nullOr types.int;
                default = null;
                description = "Optional `EMBEDDING_DIM` override.";
              };

              apiKey = mkOption {
                type = types.nullOr types.str;
                default = null;
                description = "Optional `EMBEDDING_BINDING_API_KEY` value.";
              };
            };
          };
        };

        rerank = mkOption {
          default = { };
          description = "Optional reranking settings passed to LightRAG.";
          type = types.submodule {
            options = {
              binding = mkOption {
                type = types.enum [
                  "null"
                  "cohere"
                  "jina"
                  "aliyun"
                ];
                default = "null";
                description = "Rerank binding backend exposed as `RERANK_BINDING`.";
              };

              bindingHost = mkOption {
                type = types.nullOr types.str;
                default = null;
                description = "Optional `RERANK_BINDING_HOST` override.";
              };

              model = mkOption {
                type = types.nullOr types.str;
                default = null;
                description = "Optional `RERANK_MODEL` override.";
              };

              apiKey = mkOption {
                type = types.nullOr types.str;
                default = null;
                description = "Optional `RERANK_BINDING_API_KEY` value.";
              };

              minScore = mkOption {
                type = types.float;
                default = 0.0;
                description = "Minimum rerank score threshold exposed as `MIN_RERANK_SCORE`.";
              };

              byDefault = mkOption {
                type = types.bool;
                default = true;
                description = "Enable reranking by default for queries when rerank binding is configured.";
              };

              enableChunking = mkOption {
                type = types.bool;
                default = false;
                description = "Enable Cohere-compatible document chunking before reranking.";
              };

              maxTokensPerDoc = mkOption {
                type = types.int;
                default = 4096;
                description = "Maximum tokens per document when rerank chunking is enabled.";
              };
            };
          };
        };
      };
    };
}
