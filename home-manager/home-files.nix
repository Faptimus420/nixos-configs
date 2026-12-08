{ config, ... }:

let
  config-repo = "/etc/nixos/home-manager/configs";  # This assumes /etc/nixos points to this git configuration repo
  symlink = config.lib.file.mkOutOfStoreSymlink;
in
{
  # Import Nix-based configs
  imports =
  let
    dir = ./nix;
    entries = builtins.readDir dir;
    nixFiles = builtins.filter
      (name:
        entries.${name} == "regular"
        && builtins.match ".*\\.nix" name != null
      )
      (builtins.attrNames entries);
  in
    map (name: dir + "/${name}") nixFiles;

  # Import dotfile-based (and other) configs
  # Mutable
  xdg = {
    configFile = {  # ~/.config
      "autostart".source = symlink "${config-repo}/autostart";
      "dconf/user" = {
        source = symlink "${config-repo}/dconf";
        force = true;
      };
      "hyfetch.json".source = symlink "${config-repo}/hyfetch.json";
      "OpenRGB/OpenRGB.json".source = symlink "${config-repo}/openrgb/OpenRGB.json";
      "OpenRGB/plugins/settings/EffectSettings.json".source = symlink "${config-repo}/openrgb/EffectSettings.json";
      "OpenRGB/profiles/Default.json".source = symlink "${config-repo}/openrgb/Default.json";
      "Proton/VPN/settings.json".source = symlink "${config-repo}/proton/protonvpn.json";
      "qBittorrent/qBittorrent.conf" = {
        source = symlink "${config-repo}/qBittorrent.conf";
        force = true;
      };
      "katerc".source = symlink "${config-repo}/kde/katerc";
      "konsolequickcommandsconfig".source = symlink "${config-repo}/kde/konsolequickcommandsconfig";
      "kwriterc".source = symlink "${config-repo}/kde/kwriterc";
      "mimeapps.list" = {
        source = symlink "${config-repo}/mimeapps.list";
        force = true;
      };
      "umbriel/config.toml".source = symlink "${config-repo}/noctalia/umbriel.toml";
      #"umbriel/cursor.toml".source = symlink "${config-repo}/noctalia/umbriel_cursor.toml";
      #"noctalia/config.toml".source = symlink "${config-repo}/noctalia/noctalia.toml";
      "luciole/settings.toml".source = symlink "${config-repo}/noctalia/luciole.toml";
    };
    dataFile = {  # ~/.local/share
      "applications".source = symlink "${config-repo}/applications";
      "konsole/Deafult profile.profile".source = symlink "${config-repo}/kde/Default profile.profile";
      "luciole/scripts".source = symlink "${config-repo}/noctalia/luciole_scripts";
    };
    stateFile = { # ~/.local/state
      "noctalia/settings.toml".source = symlink "${config-repo}/noctalia/noctalia.toml";
      "noctalia/plugins/data/remo/noctes".source = symlink "${config-repo}/noctalia/noctes";
    };
  };
  home.file = { # ~ generic files
    # Custom scripts
    "Scripts/backup".source = symlink "${config-repo}/scripts/backup";
    "Scripts/displays".source = symlink "${config-repo}/scripts/displays";
  };

  # Immutable

}