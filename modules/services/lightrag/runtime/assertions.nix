{
  flake.modules.nixos.lightrag =
    {
      config,
      lib,
      ...
    }:
    let
      cfg = config.local.services.lightrag;
      usesPostgres =
        builtins.elem cfg.storage.kv.backend [ "PGKVStorage" ]
        || builtins.elem cfg.storage.docStatus.backend [ "PGDocStatusStorage" ]
        || builtins.elem cfg.storage.graph.backend [ "PGGraphStorage" ]
        || builtins.elem cfg.storage.vector.backend [ "PGVectorStorage" ];
    in
    {
      config = lib.mkIf cfg.enable {
        assertions = [
          {
            assertion = lib.hasPrefix "/" cfg.dataDir;
            message = "local.services.lightrag.dataDir must be an absolute path.";
          }
          {
            assertion = lib.hasPrefix "/" cfg.inputDir;
            message = "local.services.lightrag.inputDir must be an absolute path.";
          }
          {
            assertion = lib.hasPrefix "/" cfg.logDir;
            message = "local.services.lightrag.logDir must be an absolute path.";
          }
          {
            assertion = !cfg.nginx.enable || cfg.nginx.domain != null;
            message = "local.services.lightrag.nginx.enable=true requires local.services.lightrag.nginx.domain to be set.";
          }
          {
            assertion = !cfg.enableAuth || cfg.authAccounts != "";
            message = "local.services.lightrag.enableAuth=true requires local.services.lightrag.authAccounts to be non-empty.";
          }
          {
            assertion = !cfg.enableAuth || cfg.tokenSecret != null || cfg.environmentFile != null;
            message = ''
              local.services.lightrag.enableAuth=true requires a JWT signing secret.
              Set local.services.lightrag.tokenSecret or provide TOKEN_SECRET through local.services.lightrag.environmentFile.
            '';
          }
          {
            assertion = cfg.storage.vector.backend != "qdrant" || cfg.qdrant.url != null;
            message = "local.services.lightrag.storage.vector.backend=qdrant requires local.services.lightrag.qdrant.url to be set.";
          }
          {
            assertion = !usesPostgres || cfg.postgres.database != "";
            message = "local.services.lightrag PostgreSQL-backed storage requires local.services.lightrag.postgres.database to be set.";
          }
          {
            assertion = !usesPostgres || cfg.postgres.user != "";
            message = "local.services.lightrag PostgreSQL-backed storage requires local.services.lightrag.postgres.user to be set.";
          }
          {
            assertion = cfg.storage.graph.backend != "Neo4JStorage" || cfg.neo4j.uri != null;
            message = "local.services.lightrag.storage.graph.backend=Neo4JStorage requires local.services.lightrag.neo4j.uri to be set.";
          }
        ];
      };
    };
}
