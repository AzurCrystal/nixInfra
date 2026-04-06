{
  flake.modules.nixos.xdg =
    { config, ... }:
    let
      identity = config.local.identity;
      homeDirectory = identity.homeDirectory;
      userName = identity.username;
      groupName = identity.group;
      cacheHome = "${homeDirectory}/.cache";
      configHome = "${homeDirectory}/.config";
      localDir = "${homeDirectory}/.local";
      dataHome = "${localDir}/share";
      stateHome = "${localDir}/state";
    in
    {
      preservation.preserveAt."/nix/persistence" = {
        users.${userName}.directories = [
          "Downloads"
          "Gitrepos"
          "Documents"
          ".config/systemd"
          ".local/state/nix"
          ".local/state/wireplumber"
        ];
      };

      systemd.tmpfiles.settings.preservation = {
        ${cacheHome}.d = {
          user = userName;
          group = groupName;
          mode = "0755";
        };
        ${configHome}.d = {
          user = userName;
          group = groupName;
          mode = "0755";
        };
        ${localDir}.d = {
          user = userName;
          group = groupName;
          mode = "0755";
        };
        ${dataHome}.d = {
          user = userName;
          group = groupName;
          mode = "0755";
        };
        ${stateHome}.d = {
          user = userName;
          group = groupName;
          mode = "0755";
        };
      };
    };

  flake.modules.homeManager.xdg =
    { config, ... }:
    let
      homeDirectory = config.home.homeDirectory;
      cacheHome = "${homeDirectory}/.cache";
      configHome = "${homeDirectory}/.config";
      localDir = "${homeDirectory}/.local";
      dataHome = "${localDir}/share";
      stateHome = "${localDir}/state";
    in
    {
      xdg = {
        enable = true;
        configFile = {
          "mimeapps.list" = {
            force = true;
          };
        };
        inherit
          cacheHome
          configHome
          dataHome
          stateHome
          ;

        userDirs = {
          enable = true;
          createDirectories = false;
          setSessionVariables = true;
        };

        mimeApps = {
          enable = true;
        };
      };
    };
}
