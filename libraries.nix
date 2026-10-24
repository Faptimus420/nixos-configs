{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    android-tools
    gcc
    graphviz
    libsForQt5.qt5ct
    libsForQt5.qtstyleplugin-kvantum
    nixfmt
    nixd
    piper
    sbctl
    shellcheck
    wireguard-tools
  ];
}
