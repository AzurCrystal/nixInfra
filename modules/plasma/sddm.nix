{
  flake-file.inputs = {
    silentSddm = {
      url = "github:uiriansan/SilentSDDM";
      inputs = {
        nixpkgs.follows = "nixpkgs";
      };
    };
  };

  flake.modules.nixos.plasma =
    {
      pkgs,
      lib,
      inputs,
      ...
    }:
    let
      sddm-theme = inputs.silentSddm.packages.${pkgs.stdenv.hostPlatform.system}.default.override {
        theme = "rei";
      };
    in
    {
      services.displayManager = {
        sddm = {
          enable = true;
          package = lib.mkForce pkgs.kdePackages.sddm;
          wayland = {
            enable = true;
            compositor = "kwin";
          };
          theme = sddm-theme.pname;
          extraPackages = sddm-theme.propagatedBuildInputs;
          settings = {
            General = {
              GreeterEnvironment = "QML2_IMPORT_PATH=${sddm-theme}/share/sddm/themes/${sddm-theme.pname}/components/,QT_IM_MODULE=qtvirtualkeyboard";
              InputMethod = "qtvirtualkeyboard";
            };
          };
        };
        autoLogin.enable = false;
      };

      security.pam.services.kscreenlock = {
        u2fAuth = true;
      };

      environment.systemPackages = with pkgs; [
        kdePackages.qtsvg
        kdePackages.qtvirtualkeyboard
        kdePackages.qtmultimedia
        kdePackages.sddm-kcm

        sddm-theme
        sddm-theme.test
      ];
    };
}
