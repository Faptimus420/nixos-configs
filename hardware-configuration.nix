{ config, lib, pkgs, modulesPath, ... }:

{
  imports =
    [ (modulesPath + "/installer/scan/not-detected.nix") ];

  # fstab
  fileSystems = {
    "/" =
      { device = "/dev/mapper/luks-1cccd17a-731f-4fa0-9490-cc47c4f23cd5";
        fsType = "btrfs";
        options = [
          "compress=lzo"
          "noatime"
        ];
      };
    "/home" =
      { device = "/dev/mapper/luks-1cccd17a-731f-4fa0-9490-cc47c4f23cd5";
        fsType = "btrfs";
        options = [ "subvol=home" "compress=zstd"];
      };
    "/nix" =
      { device = "/dev/mapper/luks-1cccd17a-731f-4fa0-9490-cc47c4f23cd5";
        fsType = "btrfs";
        options = [ "subvol=nix" "compress=zstd" "noatime" ];
      };
    "/boot" =
      { device = "/dev/disk/by-uuid/8C53-9F8D";
        fsType = "vfat";
        options = [ "fmask=0077" "dmask=0077" "noatime" ];
      };
    "/media/SSD" = {
      device = "/dev/disk/by-uuid/1661eb50-1d2a-4399-a7d7-d6649d3ee70d";
      fsType = "ext4";
      options = [
        "defaults"
        "users"
        "exec"
      ];
    };
    "/media/HDD" = {
      device = "/dev/disk/by-uuid/f2b6bf6d-2ed8-4d8c-b47f-9351d398db03";
      fsType = "ext4";
      options = [
        "defaults"
        "users"
        "exec"
      ];
    };
    "/media/BackupDisk" = {
      device = "//REDACTED/Backup\\040Disk";
      fsType = "cifs";
      options = [
        "credentials=/home/patrik/.smbcreds"
        "users"
        "mfsymlinks"
        "_netdev"
        "uid=1000"
        "noauto"
        "x-systemd.automount"
      ];
    };
    "/media/MediaDisk" = {
      device = "//REDACTED/Media\\040Disk";
      fsType = "cifs";
      options = [
        "credentials=/home/patrik/.smbcreds"
        "users"
        "_netdev"
        "uid=1000"
        "noauto"
        "x-systemd.automount"
      ];
    };
    "/media/WDDisk" = {
      device = "//REDACTED/WD\\040Disk";
      fsType = "cifs";
      options = [
        "credentials=/home/patrik/.smbcreds"
        "users"
        "_netdev"
        "uid=1000"
        "noauto"
        "x-systemd.automount"
      ];
    };
  };
  boot.initrd.luks.devices."luks-1cccd17a-731f-4fa0-9490-cc47c4f23cd5" = {
    device = "/dev/disk/by-uuid/1cccd17a-731f-4fa0-9490-cc47c4f23cd5";
    crypttabExtraOpts = [ "tpm2-device=auto" ]; # TPM auto-unlock
  };

  swapDevices = [
    {
      device = "/media/SSD/swapfile";
      priority = -1;
      size = 24*1024;
    }
  ];

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;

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
    };
  };
  security.rtkit.enable = true;

  # Enable Bluetooth
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = false;
  };

  # AMDGPU
  hardware = {
    graphics = {
      enable = true;
      enable32Bit = true;
    };
    amdgpu = {
      opencl.enable = true;
      zluda.enable = true;
    };
  };
  # ROCm
  nixpkgs.config.rocmSupport = true;
  environment = {
    systemPackages = with pkgs.rocmPackages; [
      rocm-runtime
      rocm-device-libs
      rocm-core
      rocm-cmake
      rocm-smi
      rocminfo
      clr
      hipblas
      hip-common
      hipcc
      miopen
      rocblas
      rocsparse
      rocrand
      roctracer
      rocprofiler
    ];
    variables = {
      ROCM_PATH="/run/current-system/sw";
      HIP_PATH="/run/current-system/sw";
      HSA_PATH="/run/current-system/sw";
      ROCM_INSTALL_DIR="/run/current-system/sw";
      HSA_OVERRIDE_GFX_VERSION="/run/current-system/sw";
    };
  };

  services.hardware.openrgb = {
    enable = true;
    package = pkgs.openrgb-with-all-plugins;
    motherboard = "amd";
  };

  # Fingerprint scanner
  services.fprintd.enable = true;
  # TBD

  services.ratbagd = {
    enable = true;
    # Overriding the nixpkgs package with a specific repo commit with a driver for ROCCAT Kone Aimo
    package = pkgs.libratbag.overrideAttrs (old: {
      version = "${old.version}-kone-aimo";

      src = pkgs.fetchFromGitHub {
        owner = "f0086";
        repo = "libratbag";
        rev = "8fa6e3e";
        hash = "sha256-0WSXcXDHn6GqIMfqcwNy/q5BX+cFhmcrT+k35q9iTCE=";
      };
    });
  };
}
