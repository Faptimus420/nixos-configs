# Home Manager config
{ ... }:

{
  imports = [
    ./apps.nix
  ];

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "xdgbackup";

    users.patrik = {
      imports = [
        ./home-manager/home-files.nix
      ];

      fonts.fontconfig.enable = true;
      home = {
        username = "patrik";
        homeDirectory = "/home/patrik";

        #sessionVariables = {};  # Extra env variables (user-level, cross-shell)

        # Initial Home Manager version
        stateVersion = "26.05";
      };

      services = {
        mpris-proxy.enable = true;
      };  # User-level services

      #systemd.user = {  # User-level systemd units
        #services = {};
        #timers = {};
      #};
    };
  };
}