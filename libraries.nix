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
    nodejs-slim
    piper
    sbctl
    shellcheck
    uv
    wireguard-tools
  ];
}
