{ inputs, ... }:
{
  flake.modules.nixos.applications.imports = with inputs.self.modules.nixos; [
    imApps
    office
    napcatAstrbot
  ];

  flake.modules.homeManager.applications.imports = with inputs.self.modules.homeManager; [
    git
    vterm
    imApps
    office
  ];
}
