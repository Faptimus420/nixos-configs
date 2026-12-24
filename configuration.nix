# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{ pkgs, lib, config, ... }:

{
  imports =
    [ ./nixos-label.nix
      ./hardware-configuration.nix
      ./impermanence.nix
      ./libraries.nix
      ./home.nix
    ];

  # Bootloader config
  systemd.services.NetworkManager-wait-online.enable = false;
  boot = {
    loader = {
      systemd-boot.enable = lib.mkForce false;  # Enable Lanzaboote for Secure Boot support
      efi.canTouchEfiVariables = true;
    };
    kernelParams = [
      "video=eDP-1:2496x1664@60"
    ];
    # Boot kernel modules
    initrd = {
      availableKernelModules = [ "nvme" "xhci_pci" "ahci" "usb_storage" "usbhid" "sd_mod" ];
      kernelModules = [ ];
    };
    kernelModules = [ "kvm-amd" ];
    extraModulePackages = [ ];

    # Secure Boot + TPM unlock
    lanzaboote = {
      enable = true;
      pkiBundle = "/var/lib/sbctl";
      measuredBoot = {
        enable = true;
        pcrs = [ 0 2 3 4 7 ];
      };
      configurationLimit = 4; # Measured boot asserts <= 4 generations are preserved
    };
  };
  hardware.amdgpu.initrd.enable = true;

  # Networking
  networking = {
    hostName = "HALCYON"; # Define your hostname.
    # wireless.enable = true;  # Enables wireless support via wpa_supplicant.

    # Configure network proxy if necessary
    # proxy.default = "http://user:password@proxy:port/";
    # proxy.noProxy = "127.0.0.1,localhost,internal.domain";

    # Enable networking
    networkmanager.enable = true;

    # Firewall
    firewall = {
      # allowedTCPPorts = [ ... ];
      # allowedUDPPorts = [ ... ];
      # Or disable the firewall altogether.
      # enable = false;
      checkReversePath = false; # Needed for ProtonVPN
    };
  };

  # Set your time zone.
  time.timeZone = "Europe/Copenhagen";

  # Select internationalisation properties.
  i18n = {
    defaultLocale = "en_DK.UTF-8";
    extraLocaleSettings = {
      LC_ADDRESS = "en_DK.UTF-8";
      LC_IDENTIFICATION = "en_DK.UTF-8";
      LC_MEASUREMENT = "en_DK.UTF-8";
      LC_MONETARY = "en_DK.UTF-8";
      LC_NAME = "en_DK.UTF-8";
      LC_NUMERIC = "en_DK.UTF-8";
      LC_PAPER = "en_DK.UTF-8";
      LC_TELEPHONE = "en_DK.UTF-8";
      LC_TIME = "en_DK.UTF-8";
    };
  };

  # DE / WM / DM (Noctalia / Umbriel / Greeter)
  programs = {
    umbriel.enable = true;
    #noctalia.enable = true;  # Configure Noctalia under home-manager
  };
  services.displayManager = {
    defaultSession = "umbriel";
    noctalia-greeter = {
      enable = true;
      passwordlessSyncUsers = [ "patrik" ];
      settings = {
        session.default = "umbriel";
        keyboard.layout = "us";
        user.default = "patrik";
        appearance = {
          scheme = "Synced";
          password_style = "random";
          font_family = "Gotham Rounded";
        };
        auth = {
          allow_empty_password = true;
          auto_start_pam = true;
        };
        output = {
          height = 1664;
          width = 2496;
          refresh_rate = 60;
          scale = 1.5;
        };
      };
    };
  };
  qt = {
    enable = true;
    platformTheme = "qt5ct";
  };
  xdg.sounds.enable = true;
  services.speechd.enable = lib.mkForce false;

  # Extra env variables (system-level, cross-shell)
  #environment.variables = {};

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users."patrik" = {
    isNormalUser = true;
    description = "Patrik";
    extraGroups = [ "networkmanager" "wheel" "video" "audio" "render" "surface-control" ];
  };

  # Fonts
  environment.systemPackages = with pkgs; [
    intel-one-mono
  ];

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # System services
  services = {
    gvfs.enable = true;
    power-profiles-daemon.enable = true;
    upower.enable = true;
    nohang.enable = true; # nohang OOM killer

    # Btrfs maintenance
    btrfs.autoScrub = {
      enable = true;
      interval = "quarterly";
      fileSystems = [ "/" ];
    };
    beesd.filesystems.root = {
      spec = "9a470265-3895-4909-ae14-19d042fd07f6";
      hashTableSizeMB = 256;
      verbosity = "crit";
      extraOptions = [
        "--thread-factor" "0.4"
      ];
    };
  };

  # systemd (system-level)
  systemd = {
    # Timers
    timers = {
      "monthly-backup".timerConfig.Persistent = true;
      "weekly-backup".timerConfig.Persistent = true;
      "btrfs-rebalance".timerConfig.Persistent = true;

    };
    # Services
    services = {
      "monthly-backup" = {
        enable = true;
        description = "Monthly system Duplicity backup";
        startAt = "monthly";
        wants = [ "network-online.target" ];
        path = with pkgs; [ bash coreutils systemd duplicity gnupg ];
        environment = {
          HOME = "/root";
          PASSPHRASE_FILE = config.sops.secrets.duplicity_passphrase.path;
        };
        serviceConfig = {
          Type="oneshot";
          User="root";
          StandardOutput="journal";
          StandardError="journal";
          ExecStartPre="/run/current-system/sw/bin/sleep 120";
        };
        unitConfig = {
          RequiresMountsFor = "/media/BackupDisk";
        };
        script = ''
          start_time=$(date '+%Y-%m-%d %H:%M:%S')
          status=0

          systemd-inhibit --what=shutdown:sleep --who=SystemBackup --why="System backup in progress" bash -c '/home/patrik/Scripts/backup/persistent_backup.sh' || status=$?

          if journalctl --since "$start_time" --grep='shutdown.*inhibited' --quiet; then
            systemctl poweroff
          fi

          exit $status
        '';
      };
      "weekly-backup" = {
        enable = true;
        description = "Weekly user Duplicity backup";
        startAt = "weekly";
        wants = [ "network-online.target" ];
        path = with pkgs; [ bash coreutils systemd duplicity gnupg ];
        environment = {
          HOME = "/root";
          PASSPHRASE_FILE = config.sops.secrets.duplicity_passphrase.path;
        };
        serviceConfig = {
          Type="oneshot";
          User="root";
          StandardOutput="journal";
          StandardError="journal";
          ExecStartPre="/run/current-system/sw/bin/sleep 120";
        };
        unitConfig = {
          RequiresMountsFor = "/media/BackupDisk";
        };
        script = ''
          start_time=$(date '+%Y-%m-%d %H:%M:%S')
          status=0

          systemd-inhibit --what=shutdown:sleep --who=UserBackup --why="User backup in progress" bash -c '/home/patrik/Scripts/backup/home_backup.sh' || status=$?

          if journalctl --since "$start_time" --grep='shutdown.*inhibited' --quiet; then
            systemctl poweroff
          fi

          exit $status
        '';
      };
      "btrfs-rebalance" = {
        enable = true;
        description = "Btrfs rebalance";
        startAt = "semiannually";
        serviceConfig = {
          Type="oneshot";
          User="root";
          StandardOutput="journal";
          StandardError="journal";
          ExecStartPre="/run/current-system/sw/bin/systemctl stop beesd@root.service";
          ExecStart="/run/current-system/sw/bin/btrfs balance start -dusage=50 -musage=50 /";
          ExecStartPost="/run/current-system/sw/bin/systemctl start beesd@root.service";
        };
        unitConfig = {
          RequiresMountsFor = "/";
        };
      };

    };
  };

  # Btrbk backups
  services.btrbk = {
    instances = {
      "system_drive" = {
        onCalendar = "daily";
        settings = {
          timestamp_format = "long";
          snapshot_preserve = "3d 4w";
          snapshot_preserve_min = "3d";
          target_preserve = "3d 4w";

          volume."/mnt/btrfs-root".subvolume = {
            "persistent" = {
              snapshot_dir = "snapshots/persistent";
              snapshot_create = "onchange";
            };
            home = {
              snapshot_dir = "snapshots/home";
              snapshot_create = "onchange";
            };
          };
        };
      };
    };
  };

  # SSH
  # Client
  programs.ssh = {
    forwardX11 = true;
    extraConfig = ''
      Include ${config.sops.secrets.ssh_lan_hosts.path}
      Include ${config.sops.secrets.ssh_SERENDIPITY.path}
    '';
  };

  # Certificates
  security.pki.certificateFiles = [
    ./assets/certs/RT-AC58U.crt
    ./assets/certs/TUF-AX3000.crt
    ./assets/certs/DISKSTATION.pem
  ];

  # sudoers
  security.sudo.extraConfig = ''
    Defaults timestamp_timeout=-1
    Defaults lecture=never
  '';

  # Enable Flakes
  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    warn-dirty = false;
  };

  # OpenVPN client configs
  services.openvpn = {
    servers = {
      home = {
        config = ''
          config ${config.sops.secrets."home.ovpn".path}
          lladdr 02:5a:3c:7e:91:04
        '';
        updateResolvConf = true;
        autoStart = false;
      };
    };
  };

  # sops-nix
  sops = {
    defaultSopsFile = ./assets/secrets/sops-nix.yaml;
    age = {
      keyFile = "/persistent/var/lib/sops-nix/key.txt";
      sshKeyPaths = [];
      generateKey = false;
    };
    gnupg.sshKeyPaths = [];

    secrets = {
      ssh_lan_hosts = { owner = "patrik"; mode = "0400"; };

      smbcreds = { owner = "root"; mode = "0400"; };
      duplicity_passphrase = { owner = "root"; mode = "0400"; };
      ssh_DISKSTATION = { owner = "patrik"; mode = "0400"; path = "/home/patrik/.ssh/DISKSTATION"; };
      ssh_routers = { owner = "patrik"; mode = "0400"; path = "/home/patrik/.ssh/routers"; };
      ssh_SERENDIPITY = { owner = "patrik"; mode = "0400"; path = "/home/patrik/.ssh/SERENDIPITY"; };
      "home.ovpn" = {
        sopsFile = ./assets/secrets/home.ovpn;
        format = "binary";
        restartUnits = [ "openvpn-home.service" ];
      };
    };
  };

  # Copy the NixOS configuration file and link it from the resulting system
  # (/run/current-system/configuration.nix). This is useful in case you
  # accidentally delete configuration.nix.
  # system.copySystemConfiguration = true;

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  #
  # Most users should NEVER change this value after the initial install, for any reason,
  # even if you've upgraded your system to a new NixOS release.
  #
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
  # to actually do that.
  #
  # This value being lower than the current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  #
  # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
  # and migrated your data accordingly.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "26.11"; # Did you read the comment?
}
