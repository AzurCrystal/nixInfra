{ inputs, ... }:
{
  flake-file.inputs = {
    flake-file = {
      url = "github:vic/flake-file";
    };
  };

  imports = with inputs.flake-file.flakeModules; [
    default
    # nix-auto-follow
    # allfollow
    import-tree
  ];

  flake-file.prune-lock.enable = false;
}
