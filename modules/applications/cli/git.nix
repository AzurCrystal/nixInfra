{
  flake.modules.homeManager.git =
    { osConfig, ... }:
    let
      identity = osConfig.local.identity;
    in
    {
      programs.git = {
        enable = true;

        signing.signByDefault = true;

        settings = {
          user = {
            name = identity.displayName;
            email = identity.email;
          };

          init.defaultBranch = "main";
        };
      };
    };
}
