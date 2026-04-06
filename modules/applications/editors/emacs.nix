{ inputs, ... }:
{
  flake-file.inputs = {
    emacs-overlay = {
      url = "github:nix-community/emacs-overlay";
      inputs = {
        nixpkgs.follows = "nixpkgs";
      };
    };
  };

  flake.modules.nixos.emacs =
    { lib, config, ... }:
    let
      userName = config.local.identity.username;
    in
    {
      environment.variables.VISUAL = lib.mkDefault "emacsclient -c";

      nixpkgs.overlays = [
        (import inputs.emacs-overlay)
      ];

      preservation.preserveAt = {
        "/nix/persistence" = {
          users.${userName} = {
            directories = [
              ".emacs.d"
            ];
            #TODO Manage with nix
            files = [
              ".spacemacs"
            ];
          };
        };
      };
    };

  flake.modules.homeManager.emacs =
    { pkgs, ... }:
    {
      programs.emacs = {
        enable = true;
        package =
          with pkgs;
          ((emacsPackagesFor emacs-pgtk).emacsWithPackages (
            epkgs: with epkgs; [
              vterm
              rime
              #FIXME broken
              #treesit-grammars.with-all-grammars
            ]
          ));
      };

      ## TODO FULLY split dependencies into devShells
      ##      BUT how services dependently enabled?

      ## TODO Spacemacs config persistence

      services.emacs = {
        enable = true;
        client = {
          enable = true;
        };
      };
    };
}
