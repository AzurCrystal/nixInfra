{ inputs, ... }:

{
  flake.modules.nixos.browsers =
    { config, ... }:
    let
      userName = config.local.identity.username;
    in
    {
      home-manager.sharedModules = [
        inputs.zen-browser.homeModules.twilight
      ];

      preservation.preserveAt = {
        "/nix/persistence" = {
          users.${userName}.directories = [
            ".zen"
            ".mozilla"
          ];
        };
      };
    };

  flake.modules.homeManager.browsers =
    { pkgs, ... }:

    {
      programs.zen-browser = {
        enable = true;
        package = inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.twilight;
        nativeMessagingHosts = [ pkgs.firefoxpwa ];
        policies = {
          AutofillAddressEnabled = true;
          AutofillCreditCardEnabled = false;
          DisableAppUpdate = true;
          DisableFeedbackCommands = true;
          DisableFirefoxStudies = true;
          DisablePocket = true;
          DisableTelemetry = true;
          DontCheckDefaultBrowser = true;
          NoDefaultBookmarks = true;
          OfferToSaveLogins = false;
          EnableTrackingProtection = {
            Value = true;
            Locked = true;
            Cryptomining = true;
            Fingerprinting = true;
          };
        };
      };

      xdg.mimeApps.defaultApplications =
        let
          browser = [ "zen.desktop" ];
        in
        {
          "application/json" = browser;
          "application/pdf" = browser;

          "text/html" = browser;
          "text/xml" = browser;
          "application/xml" = browser;
          "application/xhtml+xml" = browser;
          "application/xhtml_xml" = browser;
          "application/rdf+xml" = browser;
          "application/rss+xml" = browser;
          "application/x-extension-htm" = browser;
          "application/x-extension-html" = browser;
          "application/x-extension-shtml" = browser;
          "application/x-extension-xht" = browser;
          "application/x-extension-xhtml" = browser;

          "x-scheme-handler/about" = browser;
          "x-scheme-handler/ftp" = browser;
          "x-scheme-handler/http" = browser;
          "x-scheme-handler/https" = browser;
        };
    };

  flake-file.inputs = {
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        home-manager.follows = "home-manager";
      };
    };
  };
}
