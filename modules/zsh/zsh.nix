{
  flake.modules.nixos.zsh =
    { pkgs, config, ... }:
    let
      userName = config.local.identity.username;
    in
    {
      environment =
        let
          shellList = [ pkgs.zsh ];
        in
        {
          systemPackages = shellList;
          shells = shellList;
          enableAllTerminfo = true;
        };

      programs.zsh.enable = true;

      preservation.preserveAt = {
        "/nix/persistence" = {
          users.${userName} = {
            directories = [
              ".cache/zsh4humans"
            ];

            #TODO Manage with nix
            files = [
              ".zsh_history"
              ".zshrc"
              ".zshenv"
              ".p10k.zsh"
            ];
          };
        };
      };
    };

  flake.modules.homeManager.zsh =
    { ... }:

    {

    };
}
