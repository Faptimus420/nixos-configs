# You can use https://search.nixos.org/ to find more packages (and options).

{ pkgs, unstable, nixos-splash-plasma6, plasma-theme-master, ... }:

let # Overrides
  R_packages = pkgs.rWrapper.override{packages = with pkgs.rPackages; [
    languageserver
  ];};
in {
  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # Insecure packages
  nixpkgs.config.permittedInsecurePackages = [
    "electron-40.10.5"  # Required by WinBoat
  ];

  # Overlays
  nixpkgs.overlays = [
    (final: prev: {
      coolercontrol = unstable.coolercontrol; # AWAITING: A newer version of coolercontrol is needed, only available on unstable for now
      pythonPackagesExtensions = prev.pythonPackagesExtensions ++ [
        (pyfinal: pyprev: {
          fastmcp = pyprev.fastmcp.overridePythonAttrs (old: {
            doCheck = false;
          });
        })
      ];  # AWAITING: Overriding tests for the Python fastmcp package, needed by mcp-nixos, as there seems to be a bug at the moment preventing update
      vscode = prev.vscode.overrideAttrs (old: {
        postPatch = builtins.replaceStrings
          [ "resources/app/node_modules/@vscode/ripgrep/bin/rg" ]
          [ "resources/app/node_modules/@vscode/ripgrep-universal/bin/linux-x64/rg" ]
          old.postPatch;
      }); # AWAITING: Overriding the VsCode package to use the correct new path to the built-in ripgrep binary, as the old path is no longer valid in the latest versions of VsCode
    })
  ];

  services.flatpak.enable = true;

  # System packages and programs
  programs = {
    # Firefox - keeping it system-level so that all users can use it, and because config is managed by Mozilla Sync anyway
    firefox = {
      enable = true;
      nativeMessagingHosts.packages = [ pkgs.kdePackages.plasma-browser-integration ];
      preferences."widget.use-xdg-desktop-portal.file-picker" = 1;
    };

    # Steam - has to be system level to work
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
  };

  # Docker
  virtualisation.docker = {
    enable = true;
    enableOnBoot = true;
    storageDriver = "btrfs";
  };

  environment.systemPackages = with pkgs; [
    bash-language-server
    duplicity
    fastfetch
    hyfetch
    openrgb-with-all-plugins

    # Haskell
    cabal-install
    haskell-language-server
    ghc

    # R
    R_packages  # List defined above - note that is is system-level, it should be base packages

    # Python
    conda

    # Rust
    cargo
    clippy
    rustc
    rust-analyzer
  ] ++ (with pkgs.kdePackages; [
    # KDE packages
    filelight
    isoimagewriter
    kate
    kalk
    kjournald
    kmines
    kolourpaint
    ksystemlog
    partitionmanager
    qtwebengine
  ]);

  # User packages and home-manager programs - configs (.nix-based and dotfile-based) are done through config-files.nix
  home-manager.users.patrik = {
    home.packages = with pkgs; [
      caprine
      linssid
      nixos-splash-plasma6
      plasma-theme-master
      proton-vpn
      qbittorrent
      signal-desktop
      vlc
      winboat
    ];

    programs = {
      bash.enable = true;
      calibre.enable = true;
      claude-code.enable = true;
      git.enable = true;
      home-manager.enable = true;
      vscode.enable = true;
    };

    services = {
      flatpak = {
        enable = true;

        remotes = {
          flathub = "https://dl.flathub.org/repo/flathub.flatpakrepo";
        };

        packages = [
          "flathub:app/net.wz2100.wz2100//stable"
          "flathub:app/io.github.aandrew_me.ytdn//stable"
        ];
      };
    };
  };
}
