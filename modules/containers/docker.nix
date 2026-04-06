{
  flake.modules.nixos.docker =
    { ... }:
    {
      virtualisation.docker.enable = true;
      virtualisation.oci-containers.backend = "docker";

      preservation.preserveAt = {
        "/nix/persistence" = {
          directories = [
            "/var/lib/docker"
          ];
        };
      };
    };
}
