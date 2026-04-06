{ lib, ... }:
{
  flake.modules.nixos.router =
    { ... }:
    {
      services.postgresql = {
        ensureUsers = [
          {
            name = "vaultwarden";
            ensureDBOwnership = true;
          }
          {
            name = "blinko";
            ensureDBOwnership = true;
          }
          {
            name = "forgejo";
            ensureDBOwnership = true;
          }
          {
            name = "atticd";
            ensureDBOwnership = true;
          }
          {
            name = "hydra";
            ensureDBOwnership = true;
          }
          {
            name = "newapi";
            ensureDBOwnership = true;
            ensureClauses = {
              login = true;
            };
          }
          {
            name = "lightrag";
            ensureDBOwnership = true;
            ensureClauses = {
              login = true;
            };
          }
        ];
        ensureDatabases = [
          "vaultwarden"
          "blinko"
          "forgejo"
          "atticd"
          "hydra"
          "newapi"
          "lightrag"
        ];
        identMap = lib.mkForce ''
          superuser_map root postgres
          superuser_map postgres postgres
          superuser_map /^(.*)$  \1

          hydra hydra hydra
          hydra hydra-queue-runner hydra
          hydra hydra-www hydra
          hydra root hydra
        '';
        authentication = lib.mkForce ''
          # Network connections
          host  blinko    blinko     samenet   scram-sha-256

          # Local socket connections
          local all       hydra      peer      map=hydra
          local all       all        peer      map=superuser_map
        '';
      };
    };
}
