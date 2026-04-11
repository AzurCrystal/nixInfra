{ inputs, ... }:
{
  flake.modules.nixos.editors.imports = with inputs.self.modules.nixos; [
    vscode
  ];

  flake.modules.homeManager.editors.imports = with inputs.self.modules.homeManager; [
    editorCommon
  ];
}
