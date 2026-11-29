# You can use https://search.nixos.org/ to find more packages (and options).

{ pkgs, unstable, config, noctalia-plugins-official, noctalia-plugins-community, sidra, ... }:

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
    })
  ];

  services.flatpak.enable = true;

  # System packages and programs
  programs = {
    # Firefox - keeping it system-level so that all users can use it, and because config is managed by Mozilla Sync anyway
    firefox = {
      enable = true;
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

  # Luciole
  programs.luciole = {
    enable = true;
  };
  xdg.portal.extraPortals = [ config.programs.luciole.package ];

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
    ark
    breeze
    filelight
    gwenview
    isoimagewriter
    kate
    kalk
    kjournald
    kmines
    kolourpaint
    konsole
    ksystemlog
    kwallet
    kwalletmanager
    kwallet-pam
    okular
    partitionmanager
    qtwebengine
  ]);

  # User packages and home-manager programs - configs (.nix-based and dotfile-based) are done through config-files.nix
  home-manager.users.patrik = {
    home.packages = with pkgs; [
      caprine
      linssid
      proton-vpn
      qbittorrent
      sidra
      signal-desktop
      fluent-icon-theme
      kora-icon-theme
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

      # Noctalia plugins
      noctalia = {
        enable = true;
        settings.plugins = {
          enabled = [
            "samuelskovbakke/calculator-plus"
            "vn1k/cursor"
            "liamwh/emoji-picker"
            "vn1k/icons"
            "knyrps/nix-search"
            "omerfuyar/process-manager"
            "remo/noctes"
            "noctalia/timer"
            "0rz0rz0rz/umbriel-settings"
            "grassyloki/kwallet-secrets"
          ];
          source = [
            {
              name = "official";
              kind = "path";
              location = "${noctalia-plugins-official}";
              enabled = true;
            }
            {
              name = "community";
              kind = "path";
              location = "${noctalia-plugins-community}";
              enabled = true;
            }
          ];
        };
        extraPackages = with pkgs; [
          nix-search-tv
          fzf
          libqalculate
          zenity
          xdg-utils
          libnotify
          glib
          (python313.withPackages (ps: with ps; [ tomlkit dbus-python pygobject3 ]))
        ];
      };
    };

    services = {
      wayvnc = {
        enable = true;
        autoStart = true;
        settings = {
          address = "127.0.0.1";
          port = 3389;
        };
      };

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
