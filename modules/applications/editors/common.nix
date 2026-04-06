{
  flake.modules.homeManager.editorCommon =
    { pkgs, ... }:
    {
      home.packages =
        with pkgs;
        [
          bash-language-server
          nixd
          python3
          rust-analyzer
          pandoc
          gopls
          vscode-langservers-extracted
          yaml-language-server
        ];
    };
}
