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
  };

  # Luciole
  programs.luciole = {
    enable = true;
  };
  xdg.portal.extraPortals = [ config.programs.luciole.package ];

  environment.systemPackages = with pkgs; [
    age
    bash-language-server
    duplicity
    fastfetch
    hyfetch
    libreoffice
    sops
    wget

    # Haskell
    cabal-install
    haskell-language-server
    ghc

    # R
    R_packages  # List defined above - note that it is system-level, it should be base packages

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
      tigervnc
      fluent-icon-theme
      kora-icon-theme
      vlc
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
            "amancode22/global-menu"
            "oldirtty/color_picker"
            "muhammadessam/network-control"
            "gitgxldf1sh/proton-wireguard"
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
