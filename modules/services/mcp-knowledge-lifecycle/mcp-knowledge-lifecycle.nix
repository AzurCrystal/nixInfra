{ inputs, ... }:
{
  flake-file.inputs = {
    mcp-knowledge-lifecycle = {
      url = "git+ssh://forgejo@git.azurcrystal.com/AzurCrystal/mcp-knowledge-lifecycle.git?ref=main";
      inputs = {
        nixpkgs.follows = "nixpkgs";
      };
    };
  };

  flake.modules.nixos.mcpKnowledgeLifecycle =
    if builtins.hasAttr "mcp-knowledge-lifecycle" inputs then
      {
        config,
        lib,
        pkgs,
        ...
      }:
      let
        cfg = config.local.services.mcpKnowledgeLifecycle;
        serviceCfg = config.services.mcpKnowledgeLifecycle;
        proxyHost =
          if serviceCfg.host == "0.0.0.0" || serviceCfg.host == "::" then
            "127.0.0.1"
          else if lib.hasInfix ":" serviceCfg.host then
            "[${serviceCfg.host}]"
          else
            serviceCfg.host;
        environmentFiles = lib.unique (
          lib.optionals (serviceCfg.environmentFile != null) [ serviceCfg.environmentFile ]
          ++ lib.optionals (cfg.memoryAuth.environmentFile != null) [ cfg.memoryAuth.environmentFile ]
          ++ lib.optionals (cfg.knowledgeAuth.environmentFile != null) [ cfg.knowledgeAuth.environmentFile ]
        );
        startScript = pkgs.writeShellScript "mcp-knowledge-lifecycle-start" ''
          set -eu

          memory_token_var=${lib.escapeShellArg cfg.memoryAuth.bearerTokenVariable}
          if [ -z "''${MEMORY_MCP_BEARER_TOKEN:-}" ] && [ -n "$memory_token_var" ] && [ -n "''${!memory_token_var:-}" ]; then
            export MEMORY_MCP_BEARER_TOKEN="''${!memory_token_var}"
          fi

          knowledge_api_var=${lib.escapeShellArg cfg.knowledgeAuth.apiKeyVariable}
          if [ -z "''${KNOWLEDGE_API_KEY:-}" ] && [ -n "$knowledge_api_var" ] && [ -n "''${!knowledge_api_var:-}" ]; then
            export KNOWLEDGE_API_KEY="''${!knowledge_api_var}"
          fi

          exec ${serviceCfg.package}/bin/mcp-knowledge-lifecycle-server
        '';
      in
      {
        imports = [ inputs."mcp-knowledge-lifecycle".nixosModules.default ];

        options.local.services.mcpKnowledgeLifecycle = with lib; {
          enable = mkEnableOption "repo-local mcp-knowledge-lifecycle wrapper";

          host = mkOption {
            type = types.nullOr types.str;
            default = null;
            description = "Optional host forwarded to `services.mcpKnowledgeLifecycle.host`.";
          };

          port = mkOption {
            type = types.nullOr types.port;
            default = null;
            description = "Optional port forwarded to `services.mcpKnowledgeLifecycle.port`.";
          };

          dataDir = mkOption {
            type = types.nullOr types.str;
            default = null;
            description = "Optional data directory forwarded to `services.mcpKnowledgeLifecycle.dataDir`.";
          };

          startupPreflightMode = mkOption {
            type = types.nullOr types.str;
            default = null;
            description = "Optional startup preflight mode forwarded to `services.mcpKnowledgeLifecycle.startupPreflightMode`.";
          };

          environment = mkOption {
            type = types.attrsOf types.str;
            default = { };
            description = "Additional environment passed through to `services.mcpKnowledgeLifecycle.environment`.";
          };

          environmentFile = mkOption {
            type = types.nullOr types.path;
            default = null;
            description = "Optional EnvironmentFile forwarded to `services.mcpKnowledgeLifecycle.environmentFile`.";
          };

          knowledgeRoot = mkOption {
            type = types.nullOr types.str;
            default = null;
            description = ''
              Optional absolute shared truth-layer root.
              When unset, the upstream module default `<dataDir>/knowledge` is used.
            '';
          };

          memoryAuth = mkOption {
            default = { };
            description = "Optional secret mapping used for the upstream memory MCP bearer token.";
            type = types.submodule {
              options = {
                environmentFile = mkOption {
                  type = types.nullOr types.path;
                  default = null;
                  description = "Optional EnvironmentFile containing the upstream memory MCP token.";
                };

                bearerTokenVariable = mkOption {
                  type = types.str;
                  default = "MCP_API_KEY";
                  description = "Variable name read from the memory auth EnvironmentFile and mapped to MEMORY_MCP_BEARER_TOKEN.";
                };
              };
            };
          };

          knowledgeAuth = mkOption {
            default = { };
            description = "Optional secret mapping used for the upstream LightRAG API key.";
            type = types.submodule {
              options = {
                environmentFile = mkOption {
                  type = types.nullOr types.path;
                  default = null;
                  description = "Optional EnvironmentFile containing the upstream LightRAG API key.";
                };

                apiKeyVariable = mkOption {
                  type = types.str;
                  default = "LIGHTRAG_API_KEY";
                  description = "Variable name read from the knowledge auth EnvironmentFile and mapped to KNOWLEDGE_API_KEY.";
                };
              };
            };
          };

          nginx = mkOption {
            default = { };
            description = "Optional reverse proxy settings for mcp-knowledge-lifecycle.";
            type = types.submodule {
              options = {
                enable = mkEnableOption "reverse proxy for mcp-knowledge-lifecycle";

                domain = mkOption {
                  type = types.nullOr types.str;
                  default = null;
                  description = "Primary public domain used to expose the lifecycle facade.";
                };

                serverAliases = mkOption {
                  type = types.listOf types.str;
                  default = [ ];
                  description = "Additional server aliases for the lifecycle virtual host.";
                };

                dnsProvider = mkOption {
                  type = types.nullOr types.str;
                  default = null;
                  description = "Optional ACME DNS provider used when exposing the lifecycle facade.";
                };
              };
            };
          };
        };

        config = lib.mkIf cfg.enable {
          assertions = [
            {
              assertion = lib.hasPrefix "/" serviceCfg.dataDir;
              message = "local.services.mcpKnowledgeLifecycle.dataDir must be an absolute path.";
            }
            {
              assertion = cfg.knowledgeRoot == null || lib.hasPrefix "/" cfg.knowledgeRoot;
              message = "local.services.mcpKnowledgeLifecycle.knowledgeRoot must be an absolute path when set.";
            }
            {
              assertion = !cfg.nginx.enable || cfg.nginx.domain != null;
              message = "local.services.mcpKnowledgeLifecycle.nginx.enable=true requires local.services.mcpKnowledgeLifecycle.nginx.domain.";
            }
          ];

          services.mcpKnowledgeLifecycle =
            lib.mkMerge [
              {
                enable = true;
                environment = lib.mkMerge [
                  cfg.environment
                  (lib.mkIf (cfg.knowledgeRoot != null) {
                    KNOWLEDGE_ROOT = cfg.knowledgeRoot;
                  })
                ];
              }
              (lib.optionalAttrs (cfg.host != null) {
                host = cfg.host;
              })
              (lib.optionalAttrs (cfg.port != null) {
                port = cfg.port;
              })
              (lib.optionalAttrs (cfg.dataDir != null) {
                dataDir = cfg.dataDir;
              })
              (lib.optionalAttrs (cfg.startupPreflightMode != null) {
                startupPreflightMode = cfg.startupPreflightMode;
              })
              (lib.optionalAttrs (cfg.environmentFile != null) {
                environmentFile = cfg.environmentFile;
              })
              (lib.mkIf cfg.nginx.enable {
                allowedHosts = lib.mkDefault ([ cfg.nginx.domain ] ++ cfg.nginx.serverAliases);
              })
            ];

          systemd.tmpfiles.rules = lib.optionals (cfg.knowledgeRoot != null) [
            "d '${cfg.knowledgeRoot}' 0750 mcp-knowledge-lifecycle mcp-knowledge-lifecycle -"
          ];

          systemd.services."mcp-knowledge-lifecycle".serviceConfig = lib.mkMerge [
            {
              ExecStart = lib.mkForce "${startScript}";
            }
            (lib.mkIf (environmentFiles != [ ]) {
              EnvironmentFile = lib.mkForce environmentFiles;
            })
          ];

          local.reverseProxy.virtualHosts = lib.mkIf cfg.nginx.enable {
            mcp-knowledge-lifecycle = {
              domain = cfg.nginx.domain;
              serverAliases = cfg.nginx.serverAliases;
              dnsProvider = cfg.nginx.dnsProvider;
              locations."/" = {
                proxyPass = "http://${proxyHost}:${toString serviceCfg.port}";
                proxyWebsockets = true;
                recommendedProxySettings = true;
              };
            };
          };
        };
      }
    else
      { ... }: { };
}
