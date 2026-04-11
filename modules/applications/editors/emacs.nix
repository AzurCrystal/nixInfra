{ ... }:
{
  flake.modules.nixos.emacs =
    { lib, config, ... }:
    let
      userName = config.local.identity.username;
    in
    {
      environment.variables.VISUAL = lib.mkDefault "emacsclient -c";

      preservation.preserveAt = {
        "/nix/persistence" = {
          users.${userName} = {
            directories = [
              ".emacs.d"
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
