# Home Manager config
{ plasma-theme-master, ... }:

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

      # services = {};  # User-level services

      systemd.user = {  # User-level systemd units
        services = {
          "plasma-theme-master" = {
            Unit = {
              Description = "Plasma Theme Master daemon";
              After = [ "graphical-session.target" ];
              PartOf = [ "graphical-session.target" ];
            };

            Service = {
              ExecStart = "${plasma-theme-master}/bin/plasma-theme-master daemon";
              Restart = "on-failure";
            };

            Install = {
              WantedBy = [ "graphical-session.target" ];
            };
          };

        };
        #timers = {};
      };
    };
  };
}