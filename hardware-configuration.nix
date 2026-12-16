{ config, lib, pkgs, modulesPath, verimarkDriver, ... }:

let
  libfprintVerimark = pkgs.libfprint.overrideAttrs (old: {
    pname = "libfprint-verimark";

    nativeBuildInputs = (old.nativeBuildInputs or []) ++ [ pkgs.python3 ];  # Python is required to build

    postPatch = (old.postPatch or "") + ''
      mkdir -p libfprint/drivers
      cp -r ${verimarkDriver}/drivers/validity-0088 libfprint/drivers/validity-0088

      python3 - <<'PY'
      from pathlib import Path
      import sys, re

      driver_dir = Path("libfprint/drivers/validity-0088")
      sources = sorted(p.name for p in driver_dir.glob("*.c"))

      if not sources:
          sys.exit(f"No C sources found in {driver_dir}")

      # Register driver sources (libfprint/meson.build)
      inner = Path("libfprint/meson.build")
      text = inner.read_text()
      anchor = "driver_sources = {\n"

      if anchor not in text:
          sys.exit(f"Could not find driver_sources in {inner}")

      if "'validity_0088'" not in text:
          entry = (
              "    'validity_0088' : [\n"
              + ",\n".join(
                  f"        'drivers/validity-0088/{name}'"
                  for name in sources
              )
              + "\n    ],\n"
          )
          text = text.replace(anchor, anchor + entry, 1)

      inner.write_text(text)

      # Register driver + helper deps (meson.build, libfprint >= 1.94.100 layout).
      # Non-optional entries in drivers_info are automatically part of
      # default_drivers/all_drivers, so no all_drivers rewrite is needed.
      outer = Path("meson.build")
      text = outer.read_text()

      info_anchor = "drivers_info = {\n"
      if info_anchor not in text:
          sys.exit(f"Could not find drivers_info in {outer}")

      if "'validity_0088':" not in text:
          text = text.replace(
              info_anchor,
              info_anchor + "    'validity_0088': { 'helper': ['openssl'] },\n",
              1,
          )

      outer.write_text(text)

      # Remove device from the unsupported-device allowlist
      hwdb_file = Path("libfprint/fprint-list-udev-hwdb.c")
      hwdb_text = hwdb_file.read_text()

      start = hwdb_text.index(
          "static const FpIdEntry allowlist_id_table[] = {"
      )
      end = hwdb_text.index("};", start)

      allowlist = hwdb_text[start:end]

      pattern = (
          r"(?m)^[ \t]*\{[ \t]*\.vid[ \t]*=[ \t]*0x06cb,"
          r"[ \t]*\.pid[ \t]*=[ \t]*0x0088[ \t]*\},[ \t]*\n?"
      )

      allowlist, removed = re.subn(pattern, "", allowlist, count=1)

      if removed != 1:
          sys.exit(
              "Expected exactly one 06cb:0088 entry in "
              "libfprint's unsupported-device allowlist"
          )

      hwdb_file.write_text(
          hwdb_text[:start] + allowlist + hwdb_text[end:]
      )

      print("Removed 06cb:0088 from the unsupported-device allowlist")

      # Move the device's autosuspend entry under the custom driver
      autosuspend_file = Path("data/autosuspend.hwdb")
      autosuspend_text = autosuspend_file.read_text()

      driver_marker = "# Supported by libfprint driver validity-0088"

      if driver_marker not in autosuspend_text:
          # Remove the old entry from the generic unsupported-device section.
          autosuspend_text, removed = re.subn(
              r"(?m)^usb:v06CBp0088\*[ \t]*\n",
              "",
              autosuspend_text,
              count=1,
          )

          if removed != 1:
              sys.exit(
                  "Expected exactly one old 06CB:0088 entry "
                  "in data/autosuspend.hwdb"
              )

          # Add the entry under the custom driver's supported-device section.
          marker = "# Supported by libfprint driver vcom5s"

          if marker not in autosuspend_text:
              sys.exit(
                  "Could not find insertion point in data/autosuspend.hwdb"
              )

          new_entry = (
              "# Supported by libfprint driver validity-0088\n"
              "usb:v06CBp0088*\n"
              " ID_AUTOSUSPEND=1\n"
              " ID_PERSIST=0\n\n"
          )

          autosuspend_text = autosuspend_text.replace(
              marker,
              new_entry + marker,
              1,
          )

          autosuspend_file.write_text(autosuspend_text)

      print("Updated autosuspend metadata for validity-0088")

      print("Registered validity_0088 in drivers_info")
      PY
    '';
  });
  fprintdVerimark = pkgs.fprintd.override {
    libfprint = libfprintVerimark;
  };

in
{
  imports =
    [ (modulesPath + "/installer/scan/not-detected.nix") ];

  # fstab
  fileSystems = {
    "/mnt/btrfs-root" = {
      device = "/dev/mapper/luks-1cccd17a-731f-4fa0-9490-cc47c4f23cd5";
      fsType = "btrfs";
      options = [ "subvolid=5" "noatime" "discard=async" ];
    };
    "/" =
      { device = "/dev/mapper/luks-1cccd17a-731f-4fa0-9490-cc47c4f23cd5";
        fsType = "btrfs";
        options = [
          "subvol=rootfs"
          "compress=lzo"
          "noatime"
          "discard=async"
        ];
      };
    "/persistent" = {
      device = "/dev/mapper/luks-1cccd17a-731f-4fa0-9490-cc47c4f23cd5";
      fsType = "btrfs";
      options = [ "subvol=persistent" "compress=zstd" "noatime" "discard=async" "nosuid" "nodev" ];
      neededForBoot = true;
    };
    "/persistent/home" =
      { device = "/dev/mapper/luks-1cccd17a-731f-4fa0-9490-cc47c4f23cd5";
        fsType = "btrfs";
        options = [ "subvol=home" "compress=zstd" "discard=async" ];
        neededForBoot = true;
      };
    "/nix" =
      { device = "/dev/mapper/luks-1cccd17a-731f-4fa0-9490-cc47c4f23cd5";
        fsType = "btrfs";
        options = [ "subvol=nix" "compress=zstd" "noatime" "discard=async" ];
      };
    "/boot" =
      { device = "/dev/disk/by-uuid/8C53-9F8D";
        fsType = "vfat";
        options = [ "fmask=0077" "dmask=0077" "noatime" ];
      };
    "/var/lib/docker" = {
      device = "/dev/mapper/luks-1cccd17a-731f-4fa0-9490-cc47c4f23cd5";
      fsType = "btrfs";
      options = [ "subvol=docker" "noatime" "discard=async" ];
    };
    "/snapshots" = {
      device = "/dev/mapper/luks-1cccd17a-731f-4fa0-9490-cc47c4f23cd5";
      fsType = "btrfs";
      options = [ "subvol=snapshots" "noatime" "discard=async" ];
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
      device = "//REDACTED/Media\\040Disk";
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
      device = "//REDACTED/WD\\040Disk";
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
    powerOnBoot = true;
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
  # AWAITING: Replace with the new TheRock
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
  services.fprintd = {
    enable = true;
    package = fprintdVerimark;
  };
  security.pam.services = {
    login = {
      fprintAuth = false;
      kwallet.enable = true;
      rules.auth.fprintd = {
        order = config.security.pam.services.login.rules.auth.unix.order + 10;
        args = [ "timeout=99" ];
      };
    };
    greetd.fprintAuth = false;
    sudo.fprintAuth = true;
  };

  # Mouse configuration
  services.ratbagd = {
    enable = true;
    # AWAITING: Overriding the nixpkgs package with a specific repo commit with a driver for ROCCAT Kone Aimo
    package = pkgs.libratbag.overrideAttrs (old: {
      version = "${old.version}-kone-aimo";

      src = pkgs.fetchFromGitHub {
        owner = "f0086";
        repo = "libratbag";
        rev = "8fa6e3e";
        hash = "sha256-0WSXcXDHn6GqIMfqcwNy/q5BX+cFhmcrT+k35q9iTCE=";
      };
      patches = [];
    });
  };
}
