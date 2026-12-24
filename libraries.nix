{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    ddcutil
    gcc
    graphviz
    libsForQt5.qt5ct
    nixfmt
    nixd
    nodejs-slim
    qt6Packages.qt6ct
    sbctl
    shellcheck
    uv
    wireguard-tools
    wol
  ];
}
