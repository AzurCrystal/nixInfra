{

  flake.modules.nixos.base =
    { pkgs, lib, ... }:
    {
      time.timeZone = lib.mkDefault "Asia/Shanghai";
      environment.variables.EDITOR = "vim";
      i18n.defaultLocale = lib.mkDefault "en_US.UTF-8";
      i18n.supportedLocales = [
        "en_US.UTF-8/UTF-8"
        "zh_CN.UTF-8/UTF-8"
      ];

      environment.systemPackages = with pkgs; [
        tmux
        vim
        wget
        curl
        git
        dig
        nixfmt
        nix-output-monitor
      ];

      services.irqbalance.enable = true;
      services.acpid.enable = true;
    };

  flake.modules.homeManager.base =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        fastfetch

        zip
        xz
        unzip
        p7zip
        zstd

        ripgrep
        jq
        yq-go
        fzf
        fd
        unrar

        tree
        which
      ];
    };
}
