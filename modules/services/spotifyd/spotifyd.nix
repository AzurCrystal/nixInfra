{ inputs, ... }:
{
  flake.modules.nixos.spotifyd =
    { config, ... }:
    let
      userName = config.local.identity.username;
    in
    {
      preservation.preserveAt."/nix/persistence" = {
        users.${userName}.directories = [
          ".cache/spotifyd"
        ];
      };
    };

  flake.modules.homeManager.spotifyd =
    { config, pkgs, ... }:
    {
      services.spotifyd = {
        enable = true;
        package = inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.spotifyd;
        settings = {
          global = {
            cache_path = "${config.xdg.cacheHome}/spotifyd";
            use_mpris = true;
            dbus_type = "session";
            backend = "alsa";
            bitrate = 320;
            audio_format = "S32";
            device_type = "computer";
          };
        };
      };
    };
}
