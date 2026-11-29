{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    android-tools
    gcc
    graphviz
    libsForQt5.qt5ct
    nixfmt
    nixd
    nodejs-slim
    piper
    qt6Packages.qt6ct
    sbctl
    shellcheck
    uv
    wireguard-tools
  ];
}
