{ inputs, ... }:
{
  flake.modules.nixos.mcpMemoryService =
    {
      lib,
      pkgs,
      ...
    }:
    let
      defaultPackage = inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.mcp-memory-service;
      defaultOnnxModel = inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.mcp-memory-service-onnx-model;
    in
    {
      options.local.services.mcpMemoryService = with lib; {
        enable = mkEnableOption "mcp-memory-service";

        package = mkOption {
          type = types.package;
          default = defaultPackage;
          defaultText = literalExpression "inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.mcp-memory-service";
          description = "Package to run for the memory service.";
        };

        dataDir = mkOption {
          type = types.str;
          default = "/var/lib/mcp-memory-service";
          description = "Persistent directory for the database, caches, and downloaded runtime assets.";
        };

        user = mkOption {
          type = types.str;
          default = "mcp-memory-service";
          description = "System user used to run the service.";
        };

        group = mkOption {
          type = types.str;
          default = "mcp-memory-service";
          description = "System group used to run the service.";
        };

        createUser = mkOption {
          type = types.bool;
          default = true;
          description = "Whether to create the system user and group automatically.";
        };

        apiKey = mkOption {
          type = types.nullOr types.str;
          default = null;
          description = "Optional API key for the MCP endpoint.";
        };

        environmentFile = mkOption {
          type = types.nullOr types.path;
          default = null;
          description = "Optional systemd EnvironmentFile for secret environment variables.";
        };

        extraEnvironment = mkOption {
          type = types.attrsOf types.str;
          default = { };
          description = "Additional environment variables passed to the service.";
        };

        embeddingModel = mkOption {
          type = types.str;
          default = "all-MiniLM-L6-v2";
          description = "Embedding model name. ONNX mode currently only supports all-MiniLM-L6-v2.";
        };

        onnxModelPackage = mkOption {
          type = types.package;
          default = defaultOnnxModel;
          defaultText = literalExpression "inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.mcp-memory-service-onnx-model";
          description = "Prebuilt ONNX model package copied into the service cache at startup.";
        };

        useOnnx = mkOption {
          type = types.bool;
          default = true;
          description = "Enable ONNX embeddings for offline startup.";
        };

        offline = mkOption {
          type = types.bool;
          default = true;
          description = "Force Hugging Face libraries into offline mode.";
        };
      };
    };
}
