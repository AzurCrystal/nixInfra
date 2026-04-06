{ inputs, ... }:
{
  flake.modules.nixos.editors.imports = with inputs.self.modules.nixos; [
    cursor
    emacs
  ];

  flake.modules.homeManager.editors.imports = with inputs.self.modules.homeManager; [
    editorCommon
    emacs
  ];
}
