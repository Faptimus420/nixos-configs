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
      "OpenRGB/Default.orp".source = symlink "${config-repo}/openrgb/Default.orp";
      "OpenRGB/OpenRGB.json".source = symlink "${config-repo}/openrgb/OpenRGB.json";
      "OpenRGB/plugins/settings/EffectSettings.json".source = symlink "${config-repo}/openrgb/EffectSettings.json";
      "OpenRGB/plugins/settings/MeasureSettings.json".source = symlink "${config-repo}/openrgb/MeasureSettings.json";
      "OpenRGB/plugins/settings/effect-profiles/Default".source = symlink "${config-repo}/openrgb/Default";
      "Proton/VPN/app-config.json".source = symlink "${config-repo}/protonvpn/app-config.json";
      "Proton/VPN/settings.json".source = symlink "${config-repo}/protonvpn/settings.json";
      "qBittorrent/qBittorrent.conf" = {
        source = symlink "${config-repo}/qBittorrent.conf";
        force = true;
      };
      "dolphinrc".source = symlink "${config-repo}/kde/dolphinrc";
      "katerc".source = symlink "${config-repo}/kde/katerc";
      "kdeglobals".source = symlink "${config-repo}/kde/kdeglobals";
      "kglobalshortcuts".source = symlink "${config-repo}/kde/kglobalshortcuts";
      "knighttimerc".source = symlink "${config-repo}/kde/knighttimerc";
      "konsolequickcommandsconfig".source = symlink "${config-repo}/kde/konsolequickcommandsconfig";
      "kscreenlockerrc".source = symlink "${config-repo}/kde/kscreenlockerrc";
      "kwinrc".source = symlink "${config-repo}/kde/kwinrc";
      "kwinrulesrc".source = symlink "${config-repo}/kde/kwinrulesrc";
      "kwriterc".source = symlink "${config-repo}/kde/kwriterc";
      "mimeapps.list" = {
        source = symlink "${config-repo}/kde/mimeapps.list";
        force = true;
      };
      "plasma-org.kde.plasma.desktop-appletsrc".source = symlink "${config-repo}/kde/plasma-org.kde.plasma.desktop-appletsrc";
      "plasma-theme-masterrc".source = symlink "${config-repo}/kde/plasma-theme-masterrc";
      "plasmakeyboardrc".source = symlink "${config-repo}/kde/plasmakeyboardrc";
      "powerdevilrc".source = symlink "${config-repo}/kde/powerdevilrc";
    };
    dataFile = {  # ~/.local/share
      "applications".source = symlink "${config-repo}/applications";
      "color-schemes".source = symlink "${config-repo}/color-schemes";
      "konsole/Deafult profile.profile".source = symlink "${config-repo}/kde/Default profile.profile";
      "kxmlgui5/dolphin/doplhinui.rc".source = symlink "${config-repo}/kde/dolphinui.rc";
      "plasma_notes".source = symlink "${config-repo}/kde/plasma_notes";
      "plasma-systemmonitor".source = symlink "${config-repo}/kde/plasma-systemmonitor";
      "user-places.xbel" = {
        source = symlink "${config-repo}/user-places.xbel";
        force = true;
      };
    };
  };
  #home.file = {}; # ~ generic files

  # Immutable

}