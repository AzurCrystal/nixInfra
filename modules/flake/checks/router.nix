{ inputs, lib, ... }:
{
  perSystem =
    { pkgs, system, ... }:
    let
      checksLib = inputs.self.lib.checks.forPerSystem { inherit pkgs system; };
      routerConfig = checksLib.configFor "router";
      primaryDomain = routerConfig.local.infra.primaryDomain;
      newApiDomain = "api.${primaryDomain}";
      lightragDomain = "lightrag.${primaryDomain}";
      memoryDomain = "memory.${primaryDomain}";
      knowledgeDomain = "knowledge.${primaryDomain}";
      newApiVhost = lib.attrByPath [ newApiDomain ] { } routerConfig.local.reverseProxy.virtualHosts;
      lightragVhost = lib.attrByPath [ lightragDomain ] { } routerConfig.local.reverseProxy.virtualHosts;
      memoryVhost = lib.attrByPath [ memoryDomain ] { } routerConfig.local.reverseProxy.virtualHosts;
      knowledgeLifecycleVhost =
        lib.attrByPath [ "mcp-knowledge-lifecycle" ] { } routerConfig.local.reverseProxy.virtualHosts;
      lightragEnvironment = routerConfig.systemd.services.lightrag.environment or { };
      memoryRemoteEnvironment =
        lib.attrByPath [ "mcp-memory-service-mcp" "environment" ] { } routerConfig.systemd.services;
      knowledgeLifecycleEnvironment =
        lib.attrByPath [ "services" "mcpKnowledgeLifecycle" "environment" ] { } routerConfig;
      knowledgeLifecycleAfter =
        lib.attrByPath [ "systemd" "services" "mcp-knowledge-lifecycle" "after" ] [ ] routerConfig;
      knowledgeLifecycleWants =
        lib.attrByPath [ "systemd" "services" "mcp-knowledge-lifecycle" "wants" ] [ ] routerConfig;

      routerDaeValidated = pkgs.runCommand "router-dae-config-validates"
        {
          nativeBuildInputs = [ routerConfig.services.dae.package ];
        }
        ''
          cat > router.dae <<'EOF'
          ${builtins.unsafeDiscardStringContext checksLib.routerDaeValidationContent}
          EOF

          chmod 600 router.dae
          dae validate -c router.dae
          mkdir "$out"
        '';

      routerMosdnsValidated = pkgs.runCommand "router-mosdns-config-parses"
        {
          nativeBuildInputs = [ routerConfig.local.services.mosdns.package ];
        }
        ''
          cat > router-mosdns.json <<'EOF'
          ${builtins.unsafeDiscardStringContext routerConfig.vaultix.templates.router-mosdns.content}
          EOF

          mkdir -p "$out"
          mosdns config conv -i router-mosdns.json -o "$out/router-mosdns.yaml"
        '';

      routerAiPublicEndpointsManifest = {
        newApi = {
          configuredDomain = routerConfig.local.services.newApi.nginx.domain;
          expectedDomain = newApiDomain;
          reverseProxyDomain = newApiVhost.domain or null;
          reverseProxyProxyPass = lib.attrByPath [ "locations" "/" "proxyPass" ] null newApiVhost;
          expectedProxyPass = "http://127.0.0.1:${toString routerConfig.local.services.newApi.port}";
          serverAddress = routerConfig.local.services.newApi.serverAddress;
          expectedServerAddress = "https://${newApiDomain}";
        };

        lightrag = {
          configuredDomain = routerConfig.local.services.lightrag.nginx.domain;
          expectedDomain = lightragDomain;
          reverseProxyDomain = lightragVhost.domain or null;
          reverseProxyProxyPass = lib.attrByPath [ "locations" "/" "proxyPass" ] null lightragVhost;
          expectedProxyPass = "http://127.0.0.1:${toString routerConfig.local.services.lightrag.port}";
        };

        memory = {
          configuredDomain = routerConfig.local.services.mcpMemoryService.nginx.domain;
          expectedDomain = memoryDomain;
          reverseProxyDomain = memoryVhost.domain or null;
          dashboardProxyPass = lib.attrByPath [ "locations" "/" "proxyPass" ] null memoryVhost;
          expectedDashboardProxyPass =
            "http://127.0.0.1:${toString routerConfig.local.services.mcpMemoryService.port}";
          mcpProxyPass = lib.attrByPath [ "locations" "= /mcp" "proxyPass" ] null memoryVhost;
          expectedMcpProxyPass =
            "http://127.0.0.1:${toString routerConfig.local.services.mcpMemoryService.remotePort}/mcp";
        };

        knowledgeLifecycle = {
          configuredDomain = routerConfig.local.services.mcpKnowledgeLifecycle.nginx.domain;
          expectedDomain = knowledgeDomain;
          reverseProxyDomain = knowledgeLifecycleVhost.domain or null;
          reverseProxyProxyPass =
            lib.attrByPath [ "locations" "/" "proxyPass" ] null knowledgeLifecycleVhost;
          expectedProxyPass =
            "http://127.0.0.1:${toString routerConfig.local.services.mcpKnowledgeLifecycle.port}";
        };
      };

      routerAiPublicEndpointsOk =
        let
          newApi = routerAiPublicEndpointsManifest.newApi;
          lightrag = routerAiPublicEndpointsManifest.lightrag;
          memory = routerAiPublicEndpointsManifest.memory;
          knowledgeLifecycle = routerAiPublicEndpointsManifest.knowledgeLifecycle;
        in
        newApi.configuredDomain == newApi.expectedDomain
        && newApi.reverseProxyDomain == newApi.expectedDomain
        && newApi.reverseProxyProxyPass == newApi.expectedProxyPass
        && newApi.serverAddress == newApi.expectedServerAddress
        && lightrag.configuredDomain == lightrag.expectedDomain
        && lightrag.reverseProxyDomain == lightrag.expectedDomain
        && lightrag.reverseProxyProxyPass == lightrag.expectedProxyPass
        && memory.configuredDomain == memory.expectedDomain
        && memory.reverseProxyDomain == memory.expectedDomain
        && memory.dashboardProxyPass == memory.expectedDashboardProxyPass
        && memory.mcpProxyPass == memory.expectedMcpProxyPass
        && knowledgeLifecycle.configuredDomain == knowledgeLifecycle.expectedDomain
        && knowledgeLifecycle.reverseProxyDomain == knowledgeLifecycle.expectedDomain
        && knowledgeLifecycle.reverseProxyProxyPass == knowledgeLifecycle.expectedProxyPass;

      routerAiLifecycleBindingsManifest = {
        memoryMcpUrl = knowledgeLifecycleEnvironment.MEMORY_MCP_URL or null;
        expectedMemoryMcpUrl =
          "http://127.0.0.1:${toString routerConfig.local.services.mcpMemoryService.remotePort}/mcp";
        knowledgeRestBaseUrl = knowledgeLifecycleEnvironment.KNOWLEDGE_REST_BASE_URL or null;
        expectedKnowledgeRestBaseUrl =
          "http://127.0.0.1:${toString routerConfig.local.services.lightrag.port}";
        after = knowledgeLifecycleAfter;
        wants = knowledgeLifecycleWants;
      };

      routerAiLifecycleBindingsOk =
        let
          manifest = routerAiLifecycleBindingsManifest;
        in
        manifest.memoryMcpUrl == manifest.expectedMemoryMcpUrl
        && manifest.knowledgeRestBaseUrl == manifest.expectedKnowledgeRestBaseUrl
        && builtins.elem "mcp-memory-service-mcp.service" manifest.after
        && builtins.elem "lightrag.service" manifest.after
        && builtins.elem "mcp-memory-service-mcp.service" manifest.wants
        && builtins.elem "lightrag.service" manifest.wants;

      routerAiBackendTopologyManifest = {
        newApiDatabaseBackend = routerConfig.local.services.newApi.database.backend;
        expectedNewApiDatabaseBackend = "postgresql";
        newApiPostgresHost = routerConfig.local.services.newApi.postgres.host;
        expectedNewApiPostgresHost = "/run/postgresql";
        lightragVectorBackend = routerConfig.local.services.lightrag.storage.vector.backend;
        expectedLightragVectorBackend = "qdrant";
        lightragGraphBackend = routerConfig.local.services.lightrag.storage.graph.backend;
        expectedLightragGraphBackend = "Neo4JStorage";
        qdrantUrl = lightragEnvironment.QDRANT_URL or null;
        expectedQdrantUrl = "http://127.0.0.1:6333";
        neo4jUri = lightragEnvironment.NEO4J_URI or null;
        expectedNeo4jUri = "neo4j://127.0.0.1:7687";
        workspace = routerConfig.local.aiStack.workspace;
        lightragWorkspace = lightragEnvironment.WORKSPACE or null;
        qdrantWorkspace = lightragEnvironment.QDRANT_WORKSPACE or null;
        neo4jWorkspace = lightragEnvironment.NEO4J_WORKSPACE or null;
        postgresWorkspace = lightragEnvironment.POSTGRES_WORKSPACE or null;
        memoryRemoteHost = memoryRemoteEnvironment.MCP_SSE_HOST or null;
        expectedMemoryRemoteHost = routerConfig.local.services.mcpMemoryService.remoteListenAddress;
        memoryRemotePort = memoryRemoteEnvironment.MCP_SSE_PORT or null;
        expectedMemoryRemotePort = toString routerConfig.local.services.mcpMemoryService.remotePort;
      };

      routerAiBackendTopologyOk =
        let
          manifest = routerAiBackendTopologyManifest;
        in
        manifest.newApiDatabaseBackend == manifest.expectedNewApiDatabaseBackend
        && manifest.newApiPostgresHost == manifest.expectedNewApiPostgresHost
        && manifest.lightragVectorBackend == manifest.expectedLightragVectorBackend
        && manifest.lightragGraphBackend == manifest.expectedLightragGraphBackend
        && manifest.qdrantUrl == manifest.expectedQdrantUrl
        && manifest.neo4jUri == manifest.expectedNeo4jUri
        && manifest.lightragWorkspace == manifest.workspace
        && manifest.qdrantWorkspace == manifest.workspace
        && manifest.neo4jWorkspace == manifest.workspace
        && manifest.postgresWorkspace == manifest.workspace
        && manifest.memoryRemoteHost == manifest.expectedMemoryRemoteHost
        && manifest.memoryRemotePort == manifest.expectedMemoryRemotePort;
    in
    {
      checks = lib.mkIf checksLib.enabled {
        router-dae-template = checksLib.mkRenderedTextCheck
          "router-dae-template"
          routerConfig.vaultix.templates.router-dae.content;
        router-dae-config-validates = routerDaeValidated;
        router-mosdns-template = checksLib.mkRenderedTextCheck
          "router-mosdns-template"
          routerConfig.vaultix.templates.router-mosdns.content;
        router-mosdns-config-parses = routerMosdnsValidated;
        router-pppoe-auth-template = checksLib.mkRenderedTextCheck
          "router-pppoe-auth-template"
          routerConfig.vaultix.templates.pppoe-unicom-auth.content;
        router-ai-public-endpoints = checksLib.mkCheckedJsonCheck
          "router-ai-public-endpoints"
          routerAiPublicEndpointsOk
          ''
            router AI public endpoint drift detected: ${
              builtins.toJSON routerAiPublicEndpointsManifest
            }
          ''
          routerAiPublicEndpointsManifest;
        router-ai-lifecycle-bindings = checksLib.mkCheckedJsonCheck
          "router-ai-lifecycle-bindings"
          routerAiLifecycleBindingsOk
          ''
            router AI lifecycle binding drift detected: ${
              builtins.toJSON routerAiLifecycleBindingsManifest
            }
          ''
          routerAiLifecycleBindingsManifest;
        router-ai-backend-topology = checksLib.mkCheckedJsonCheck
          "router-ai-backend-topology"
          routerAiBackendTopologyOk
          ''
            router AI backend topology drift detected: ${
              builtins.toJSON routerAiBackendTopologyManifest
            }
          ''
          routerAiBackendTopologyManifest;
      };
    };
}
