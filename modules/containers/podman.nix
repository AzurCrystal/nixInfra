{
  flake.modules.nixos.podman =
    { ... }:
    {
      virtualisation.podman.enable = true;
      virtualisation.oci-containers.backend = "podman";

      preservation.preserveAt = {
        "/nix/persistence" = {
          directories = [
            "/var/lib/containers"
          ];
        };
      };
    };
}
