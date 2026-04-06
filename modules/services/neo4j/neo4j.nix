{ ... }:
{
  flake.modules.nixos.neo4j =
    { ... }:
    {
      services.neo4j = {
        enable = true;
        directories.home = "/opt/ai/neo4j";
        defaultListenAddress = "127.0.0.1";
        http.enable = false;
        https.enable = false;
        bolt.enable = true;
        bolt.listenAddress = ":7687";
        bolt.tlsLevel = "DISABLED";
        extraServerConfig = ''
          server.memory.heap.initial_size=1536m
          server.memory.heap.max_size=1536m
          server.memory.pagecache.size=2048m
          server.memory.off_heap.transaction_max_size=256m
        '';
      };
    };
}
