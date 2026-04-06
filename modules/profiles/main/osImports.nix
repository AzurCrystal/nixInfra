{ inputs, ... }:
{
  flake.modules = {
    nixos.main.imports = with inputs.self.modules.nixos; [
      desktop
      nvidia
      ai
      factorio
      minecraft
    ];

    homeManager.main.imports = with inputs.self.modules.homeManager; [
      desktop
    ];
  };
}
