# You can use https://search.nixos.org/ to find more packages (and options).

{ pkgs, lib, unstable, config, noctalia-plugins-official, noctalia-plugins-community, sidra, ... }:

let # Overrides
  R_packages = pkgs.rWrapper.override{packages = with pkgs.rPackages; [
    languageserver
  ];};
in {
  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # Insecure packages
  #nixpkgs.config.permittedInsecurePackages = [];

  # Overlays
  #nixpkgs.overlays = [];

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
          PROTON_ENABLE_WAYLAND = "1";
          PROTON_FSR4_UPGRADE = "1";
          PROTON_USE_PIPEWIRE = "1";
          GAMEMODERUN = "1";
        };
      };
      extraCompatPackages = with pkgs; [
        proton-ge-bin
      ];
    };
    gamemode = {
      enable = true;
      settings = {
        custom = {
          start = "${pkgs.power-profiles-daemon}/bin/powerprofilesctl set performance";
          end = "${pkgs.power-profiles-daemon}/bin/powerprofilesctl set balanced";
        };
      };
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
    age
    bash-language-server
    duplicity
    fastfetch
    hyfetch
    openrgb-with-all-plugins
    sops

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
  environment.pathsToLink = [ "/libexec" ];

  # User packages and home-manager programs - configs (.nix-based and dotfile-based) are done through config-files.nix
  home-manager.users.patrik = {
    home.packages = with pkgs; [
      caprine
      linssid
      proton-vpn-cli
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
            "liamwh/emoji-picker"
            "vn1k/icons"
            "knyrps/nix-search"
            "omerfuyar/process-manager"
            "remo/noctes"
            "noctalia/timer"
            "0rz0rz0rz/umbriel-settings"
            "grassyloki/kwallet-secrets"
            "blackbartblues/audio-switcher"
            "riversyx/noctaproton-vpn"
            "amancode22/global-menu"
            "oldirtty/color_picker"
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
        package = pkgs.symlinkJoin {
          name = "noctalia";
          paths = [ pkgs.noctalia ];
          meta.mainProgram = "noctalia";
          nativeBuildInputs = [ pkgs.makeWrapper ];
          postBuild = "wrapProgram $out/bin/noctalia --prefix PATH : ${lib.makeBinPath [
            pkgs.nix-search-tv
            pkgs.fzf
            pkgs.libqalculate
            pkgs.xdg-utils
            pkgs.libnotify
            pkgs.glib
            pkgs.wtype
            pkgs.hyprpicker
            (pkgs.python313.withPackages (ps: with ps; [ tomlkit dbus-python pygobject3 ]))
          ]}";
        };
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
