{ ... }:
{
  flake.modules.nixos.mcpMemoryService =
    { lib, ... }:
    {
      options.local.services.mcpMemoryService = with lib; {
        listenAddress = mkOption {
          type = types.str;
          default = "127.0.0.1";
          description = "Host address for the HTTP dashboard listener.";
        };

        port = mkOption {
          type = types.port;
          default = 8000;
          description = "HTTP dashboard port used by `memory server --http`.";
        };

        remoteListenAddress = mkOption {
          type = types.str;
          default = "127.0.0.1";
          description = "Host address for the MCP Streamable HTTP/SSE listener.";
        };

        remotePort = mkOption {
          type = types.port;
          default = 8765;
          description = "MCP Streamable HTTP/SSE port used when remote transport is enabled.";
        };

        openFirewall = mkOption {
          type = types.bool;
          default = false;
          description = "Open the backend dashboard and remote transport ports in the firewall for direct access.";
        };

        enableDashboard = mkOption {
          type = types.bool;
          default = true;
          description = "Run the HTTP dashboard and REST API service.";
        };

        streamableHttp = mkOption {
          type = types.bool;
          default = false;
          description = "Enable Streamable HTTP transport for remote MCP clients.";
        };

        sse = mkOption {
          type = types.bool;
          default = false;
          description = "Enable legacy SSE transport for MCP clients.";
        };

        allowAnonymousAccess = mkOption {
          type = types.bool;
          default = false;
          description = "Allow unauthenticated access to the dashboard API and MCP endpoint.";
        };

        enableMdns = mkOption {
          type = types.bool;
          default = false;
          description = "Advertise the service over mDNS.";
        };

        enableConsolidation = mkOption {
          type = types.bool;
          default = false;
          description = "Enable the background consolidation scheduler.";
        };

        enableOauth = mkOption {
          type = types.bool;
          default = false;
          description = "Enable OAuth-protected MCP endpoints.";
        };
      };
    };
}
