# You can use https://search.nixos.org/ to find more packages (and options).

{ pkgs, config, ... }:

let # Overrides
  R_packages = pkgs.rWrapper.override{packages = with pkgs.rPackages; [
    languageserver
  ];};

  unstable_channel = import (fetchTarball {
    url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.xz";
  }) {
    inherit (pkgs.stdenv.hostPlatform) system;
    config = config.nixpkgs.config;
  };  # Unstable channel, if needed
in {
  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # Insecure packages
  nixpkgs.config.permittedInsecurePackages = [
    "electron-40.10.5"  # Required by WinBoat
  ];

  nixpkgs.overlays = [
    (final: prev: {
      coolercontrol = unstable_channel.coolercontrol; # A newer version of coolercontrol is needed, only available on unstable for now
    })
  ];
  programs = {
  # Firefox
    firefox = {
      enable = true;
    };

    # Steam
    steam = {
      enable = true;
      remotePlay.openFirewall = true;
      localNetworkGameTransfers.openFirewall = true;
      package = pkgs.steam.override {
        extraEnv = {
          # Global env vars
          GAMEMODERUN = "1";
        };
      };
    };
    gamemode = {
      enable = true;
      #settings = {};
    };

    coolercontrol.enable = true;
    git.enable = true;
  };

  # Docker
  virtualisation.docker = {
    enable = true;
    enableOnBoot = true;
    storageDriver = "btrfs";
  };

  # System packages
  environment.systemPackages = with pkgs; [
    duplicity
    openrgb-with-all-plugins
    vlc
    winboat

    # Haskell
    cabal-install
    haskell-language-server
    ghc

    # R
    rWrapper
    R_packages  # List defined above

    # Python
    conda

    # Rust
    cargo
    clippy
    rustc
  ];

  # User packages
  users.users."patrik" = {
      packages = with pkgs; [
        calibre
        caprine
        linssid
        protonvpn-gui
        qbittorrent
        signal-desktop
        vscode  # I'm not defining extensions declaratively because it's annoying

        # KDE packages
        kdePackages.filelight
        kdePackages.isoimagewriter
        kdePackages.kate
        kdePackages.kalk
        kdePackages.kjournald
        kdePackages.kmines
        kdePackages.kolourpaint
        kdePackages.kpmcore
        kdePackages.ksystemlog
        kdePackages.qtwebengine
    ];
  };

  # Flatpak
  services.flatpak.enable = true;
}
