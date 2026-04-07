{ inputs, ... }:
{
  flake.modules = {
    nixos."wsl-main".imports = with inputs.self.modules.nixos; [
      homeManager
      zsh
      pgp
      gh
    ];

    homeManager."wsl-main".imports = with inputs.self.modules.homeManager; [
      base
      tools
      git
      direnv
      editorCommon
    ];
  };
}
