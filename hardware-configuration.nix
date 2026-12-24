{ config, lib, pkgs, modulesPath, ... }:

let
  tpmAcpiOverride = # The TPM driver needs an override, as the kernel ACPI converter attempts to map it to reserved memory space
    pkgs.runCommand "tpm-acpi-override.cpio"
      {
        nativeBuildInputs = [
          pkgs.acpica-tools
          pkgs.cpio
        ];
      }
      ''
        mkdir -p kernel/firmware/acpi
        iasl -p kernel/firmware/acpi/ssdt-tpm ${./assets/ssdt-tpm.dsl}
        find kernel | sort | cpio -o -H newc --reproducible > $out
      '';
in
{
  imports =
    [ (modulesPath + "/installer/scan/not-detected.nix") ];

  # fstab
  fileSystems = {
    "/mnt/btrfs-root" = {
      device = "/dev/mapper/luks-7b22f8ea-c986-456e-b994-e1b21c560b2a";
      fsType = "btrfs";
      options = [ "subvolid=5" "noatime" "discard=async" ];
    };
    "/" =
      { device = "/dev/mapper/luks-7b22f8ea-c986-456e-b994-e1b21c560b2a";
        fsType = "btrfs";
        options = [
          "subvol=rootfs"
          "compress=lzo"
          "noatime"
          "discard=async"
        ];
      };
    "/persistent" = {
      device = "/dev/mapper/luks-7b22f8ea-c986-456e-b994-e1b21c560b2a";
      fsType = "btrfs";
      options = [ "subvol=persistent" "compress=zstd" "noatime" "discard=async" "nosuid" "nodev" ];
      neededForBoot = true;
    };
    "/persistent/home" =
      { device = "/dev/mapper/luks-7b22f8ea-c986-456e-b994-e1b21c560b2a";
        fsType = "btrfs";
        options = [ "subvol=home" "compress=zstd" "discard=async" ];
        neededForBoot = true;
      };
    "/nix" =
      { device = "/dev/mapper/luks-7b22f8ea-c986-456e-b994-e1b21c560b2a";
        fsType = "btrfs";
        options = [ "subvol=nix" "compress=zstd" "noatime" "discard=async" ];
      };
    "/boot" =
      { device = "/dev/disk/by-uuid/81A9-2B6F";
        fsType = "vfat";
        options = [ "fmask=0077" "dmask=0077" "noatime" ];
      };
    "/snapshots" = {
      device = "/dev/mapper/luks-7b22f8ea-c986-456e-b994-e1b21c560b2a";
      fsType = "btrfs";
      options = [ "subvol=snapshots" "noatime" "discard=async" ];
    };

    "/media/BackupDisk" = {
      device = "//192.168.7.20/Backup\\040Disk";
      fsType = "cifs";
      options = [
        "credentials=${config.sops.secrets.smbcreds.path}"
        "users"
        "mfsymlinks"
        "_netdev"
        "uid=1000"
        "noauto"
        "x-systemd.automount"
      ];
    };
    "/media/MediaDisk" = {
      device = "//192.168.7.20/Media\\040Disk";
      fsType = "cifs";
      options = [
        "credentials=${config.sops.secrets.smbcreds.path}"
        "users"
        "_netdev"
        "uid=1000"
        "noauto"
        "x-systemd.automount"
      ];
    };
    "/media/WDDisk" = {
      device = "//192.168.7.20/WD\\040Disk";
      fsType = "cifs";
      options = [
        "credentials=${config.sops.secrets.smbcreds.path}"
        "users"
        "_netdev"
        "uid=1000"
        "noauto"
        "x-systemd.automount"
      ];
    };
  };
  boot.initrd.luks.devices."luks-7b22f8ea-c986-456e-b994-e1b21c560b2a" = {
    device = "/dev/disk/by-uuid/7b22f8ea-c986-456e-b994-e1b21c560b2a";
    crypttabExtraOpts = [ "tpm2-device=auto" ]; # TPM auto-unlock
  };

  swapDevices = [
    {
      device = "/swapfile";
      priority = -1;
      size = 16*1024;
    }
  ];
  # zswap
  boot.zswap = {
    enable = true;
    compressor = "lz4hc";
  };

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
  # Surface firmware
  hardware.microsoft-surface.kernelVersion = "stable";
  services = {
    tlp.enable = false;
    iptsd.enable = false;
  };
  boot.initrd.kernelModules = [
    "8250_dw"
    "surface_aggregator"
    "surface_aggregator_registry"
    "surface_aggregator_hub"
    "surface_hid_core"
    "surface_hid"
  ];
  boot.initrd.prepend = [ "${tpmAcpiOverride}" ];
  services.logind.settings.Login.HandlePowerKey = "ignore";

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Enable sound with pipewire.
  services = {
    pulseaudio.enable = false;
    pipewire = {
      enable = true;
      alsa = {
        enable = true;
        support32Bit = true;
      };
      pulse.enable = true;
      # Analog/hardware mic control on the Surface is all wrong - enabling soft mixer so that Capture levels can be fixed and persisted
      wireplumber.extraConfig."51-soft-mixer" = {
        "monitor.alsa.rules" = [{
          matches = [{ "device.name" = "~alsa_card.pci-.*"; }];
          actions.update-props."api.alsa.soft-mixer" = true;
        }];
      };
    };
  };
  security.rtkit.enable = true;
  hardware.alsa.enablePersistence = true;

  # Enable Bluetooth
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };

  # AMDGPU
  hardware = {
    graphics.enable = true;
    amdgpu.opencl.enable = true;
  };

  # Gaze
  services.gaze = {
    enable = true;
    gui.enable = true;
    mutableConfig = true;
    kde = {
      loginScreen = true;
      unlockKwallet = true;
    };
  };
  nix.settings = {
    substituters = [ "https://packages.gundulabs.com/nix" ];
    trusted-public-keys = [ "packages.gundulabs.com-1:uY5WonaqWCfZZgW0ICD5iCOKYykuy/8uwKko9g2z0AQ=" ];
  };
  security.pam.services = {
    greetd = {
      kwallet.enable = true;
      gaze = {
        enable = true;
        simultaneous = true;
      };
    };
    login.gaze = {
      enable = true;
      simultaneous = true;
    };
    sudo.gaze = {
      enable = true;
      simultaneous = true;
    };
    polkit-1.gaze = {
      enable = true;
      simultaneous = true;
    };
  };
}
