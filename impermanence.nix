{ pkgs, ... }:

let
  symlink = f: { file = f; method = "symlink"; };
in
{
  boot.initrd.systemd = {
    storePaths = [
      "${pkgs.btrfs-progs}/bin/btrfs"
      "${pkgs.findutils}/bin/find"
    ];
    services."wipe-root" = {
      unitConfig.DefaultDependencies = false;
      serviceConfig.Type = "oneshot";
      wantedBy = [ "initrd.target" ];
      before = [ "sysroot.mount" ];
      requires = [ "dev-mapper-luks\\x2d1cccd17a\\x2d731f\\x2d4fa0\\x2d9490\\x2dcc47c4f23cd5.device" ];
      after = [
        "dev-mapper-luks\\x2d1cccd17a\\x2d731f\\x2d4fa0\\x2d9490\\x2dcc47c4f23cd5.device"
        "local-fs-pre.target"
      ];
      script = let
        btrfs = "${pkgs.btrfs-progs}/bin/btrfs";
        find = "${pkgs.findutils}/bin/find";
      in ''
        mkdir /btrfs_tmp
        mount -t btrfs -o subvolid=5 /dev/mapper/luks-1cccd17a-731f-4fa0-9490-cc47c4f23cd5 /btrfs_tmp
        trap 'umount /btrfs_tmp' EXIT
        if [[ -e /btrfs_tmp/rootfs ]]; then
          mkdir -p /btrfs_tmp/old_roots
          timestamp=$(date --date="@$(stat -c %Y /btrfs_tmp/rootfs)" "+%Y-%m-%-d_%H:%M:%S")
          mv /btrfs_tmp/rootfs "/btrfs_tmp/old_roots/$timestamp"
        fi

        for i in $(${find} /btrfs_tmp/old_roots/ -maxdepth 1 -mtime +5); do
            ${btrfs} subvolume delete --recursive "$i"
        done

        ${btrfs} subvolume create /btrfs_tmp/rootfs
      '';
    };
  };

  system.activationScripts = {
    restoreShadow = {
      deps = [ "specialfs"];
      text = ''
        if [ -e /persistent/etc/shadow ]; then
          cp -a /persistent/etc/shadow /etc/shadow
        fi
      '';
    };
    saveShadow = {
      deps = [ "users" ];
      text = ''
        mkdir -p /persistent/etc
        cp -a /etc/shadow /persistent/etc/shadow.tmp
        mv /persistent/etc/shadow.tmp /persistent/etc/shadow
      '';
    };
    users.deps = [ "restoreShadow" ];
  };
  systemd = {
    tmpfiles.rules = [ "L+ /etc/nixos - - - - /home/patrik/Projects/NixOS" ];
    paths.persist-shadow = {
      wantedBy = [ "paths.target" ];
      pathConfig.PathChanged = "/etc/shadow";
    };
    services.persist-shadow = {
      serviceConfig.Type = "oneshot";
      script = ''
        cp -a /etc/shadow /persistent/etc/shadow.tmp
        mv /persistent/etc/shadow.tmp /persistent/etc/shadow
      '';
    };
  };

  environment = {
    etc."machine-id".text = "b3bbe6145074414da198e798f0a85031";
    persistence."/persistent" = {
      enable = true;
      hideMounts = true;
      directories = [
        "/var/log"
        "/var/lib/bluetooth"
        "/var/lib/coolercontrol"
        "/var/lib/nixos"
        "/var/lib/systemd/coredump"
        "/var/lib/systemd/timers"
        "/var/lib/systemd/rfkill"
        "/var/lib/sbctl"
        "/var/lib/fprint"
        "/var/lib/NetworkManager"
        "/var/lib/flatpak"
        "/var/lib/AccountsService"
        "/var/lib/pcrlock.d"
        "/var/lib/power-profiles-daemon"
        "/var/lib/upower"
        "/var/lib/OpenRGB/profiles"
        #"/var/lib/cups"
        "/etc/NetworkManager/system-connections"
        "/etc/coolercontrol"
        "/root/.cache/duplicity"
        "/root/.gnupg"
      ];
      files = [
        "/etc/ssh/ssh_host_ed25519_key"
        "/etc/ssh/ssh_host_rsa_key"
        "/etc/ssh/ssh_host_ed25519_key.pub"
        "/etc/ssh/ssh_host_rsa_key.pub"
        "/etc/ssh/ssh_host_mldsa44_ed25519_key"
        "/etc/ssh/ssh_host_mldsa44_ed25519_key.pub"
        "/root/.duplicity-passphrase"
        "/var/lib/OpenRGB/OpenRGB.json"
        "/var/lib/systemd/pcrlock.json"
      ];
    };
  };
  home-manager.users.patrik.home.persistence."/persistent" = {
    allowTrash = true;
    directories = [
      "Desktop"
      "Documents"
      "Downloads"
      "Pictures"
      "Projects"
      "Scripts"
      "Templates"
      "winboat"
      ".anaconda"
      ".cargo"
      ".claude"
      ".conda"
      ".config/calibre"
      ".config/Caprine"
      ".config/Code"
      ".config/gtk-3.0"
      ".config/gtk-4.0"
      ".config/kalk"
      ".config/kate"
      ".config/libaccounts-glib"
      ".config/mozilla/firefox"
      ".config/org.coolercontrol.CoolerControl"
      ".config/qBittorrent"
      ".config/qt5ct"
      ".config/qt6ct"
      ".config/Sidra"
      ".config/Signal"
      ".config/unity3d/Spooky Doorway/The Seance of Blake Manor"
      ".config/vlc"
      ".config/winboat"
      ".dotnet"
      { directory = ".gnupg"; mode = "0700"; }
      ".icons"
      ".local/state"
      ".local/share/flatpak"
      ".local/share/fonts"
      ".local/share/color-schemes"
      ".local/share/konsole"
      ".local/share/kwalletd"
      #".local/share/noctalia"
      ".local/share/Opus Magnum"
      ".local/share/qBittorrent"
      ".local/share/Steam"
      ".local/share/Tabletop Simulator"
      ".local/share/Trash"
      ".local/share/uv"
      ".local/share/org.coolercontrol.CoolerControl"
      ".pki"
      { directory = ".ssh"; mode = "0700"; }
      ".steam"
      ".var/app/io.github.aandrew_me.ytdn"
      ".vscode-shared"
      ".winboat"
    ];
    files = [
      (symlink ".bash_history")
      (symlink ".claude.json")
      ".smbcreds"
      (symlink ".config/kcalcrc")
      (symlink ".config/konsolerc")
      ".config/umbriel/display.toml"
      (symlink ".local/share/recently-used.xbel")
    ];
  };
}