{
  flake.modules.nixos."wsl-main" =
    {
      config,
      inputs,
      lib,
      pkgs,
      ...
    }:
    let
      userName = config.local.identity.username;
      system = pkgs.stdenv.hostPlatform.system;
    in
    {
      system.stateVersion = "23.11";

      i18n.defaultLocale = "zh_CN.UTF-8";
      i18n.supportedLocales = lib.mkAfter [
        "en_GB.UTF-8/UTF-8"
      ];

      nix.settings.trusted-users = [ userName ];

      users.users.${userName}.shell = lib.mkForce pkgs.zsh;

      local.nix.cacheProfiles = [ "claude-code" ];
      nixpkgs.overlays = [
        inputs.claude-code.overlays.default
      ];

      environment.systemPackages =
        with pkgs;
        [
          gnupg
          pinentry-curses
          just
          nil
          nodejs
          pnpm
          uv
          claude-code-bun
        ]
        ++ [
          inputs.codex-cli-nix.packages.${system}.default
        ];

      programs.nix-ld.enable = true;
    };

  flake.modules.homeManager."wsl-main" =
    { ... }:
    {
      home.stateVersion = "23.11";

      programs.git.signing.format = "openpgp";
    };
}
