{ inputs, ... }:
{
  flake.modules.nixos.router.imports = with inputs.self.modules.nixos; [
    vaultwarden
    forgejo
    hydra
    # attic
  ];
}
