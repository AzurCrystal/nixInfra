{ ... }:

{
  # https://github.com/LostAttractor/Router/blob/master/configuration/network/mosdns.nix
  flake.modules.nixos.mosdns =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      cfg = config.local.services.mosdns;
      configFormat = pkgs.formats.yaml { };
      configFile =
        if cfg.configFile != null then cfg.configFile else configFormat.generate "mosdns.yaml" cfg.config;
    in
    {
      options.local.services.mosdns = {
        enable = lib.mkEnableOption "mosdns service";
        package = lib.mkPackageOption pkgs "mosdns" { default = [ "mosdns" ]; };
        configFile = lib.mkOption {
          type = lib.types.nullOr lib.types.path;
          default = null;
          description = "The absolute path to the configuration file.";
        };
        config = lib.mkOption {
          type = configFormat.type;
          default = { };
          description = "The configuration attribute set.";
        };
      };

      config = lib.mkIf cfg.enable {
        assertions = [
          {
            assertion = (cfg.configFile != null) -> (cfg.config == { });
            message = "Either but not both `configFile` and `config` should be specified for mosdns.";
          }
        ];

        systemd.services.mosdns = {
          description = "mosdns Daemon";
          after = [ "network.target" ];
          wantedBy = [ "multi-user.target" ];
          restartTriggers = [ configFile ];
          serviceConfig = {
            ExecStart = "${cfg.package}/bin/mosdns start -c ${configFile}";
          };
        };

        environment.systemPackages = [ cfg.package ];
      };
    };
}
