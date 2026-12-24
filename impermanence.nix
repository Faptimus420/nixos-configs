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
      requires = [ "dev-mapper-luks\\x2d7b22f8ea\\x2dc986\\x2d456e\\x2db994\\x2de1b21c560b2a.device" ];
      after = [
        "dev-mapper-luks\\x2d7b22f8ea\\x2dc986\\x2d456e\\x2db994\\x2de1b21c560b2a.device"
        "local-fs-pre.target"
      ];
      script = let
        btrfs = "${pkgs.btrfs-progs}/bin/btrfs";
        find = "${pkgs.findutils}/bin/find";
      in ''
        mkdir /btrfs_tmp
        mount -t btrfs -o subvolid=5 /dev/mapper/luks-7b22f8ea-c986-456e-b994-e1b21c560b2a /btrfs_tmp
        trap 'umount /btrfs_tmp' EXIT
        if [[ -e /btrfs_tmp/rootfs ]]; then
          mkdir -p /btrfs_tmp/old_roots
          timestamp=$(date --date="@$(stat -c %Y /btrfs_tmp/rootfs)" "+%Y-%m-%-d_%H:%M:%S")
          mv /btrfs_tmp/rootfs "/btrfs_tmp/old_roots/$timestamp"
        fi

        for i in $(${find} /btrfs_tmp/old_roots/ -maxdepth 1 -mtime +2); do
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
    etc."machine-id".text = "017420613a7a46ed8c5ff693be1725f2";
    persistence."/persistent" = {
      enable = true;
      hideMounts = true;
      directories = [
        "/var/cache/gaze"
        "/var/log"
        "/var/lib/alsa"
        "/var/lib/bluetooth"
        "/var/lib/gaze"
        "/var/lib/nixos"
        "/var/lib/systemd/coredump"
        "/var/lib/systemd/timers"
        "/var/lib/systemd/rfkill"
        "/var/lib/sbctl"
        "/var/lib/NetworkManager"
        "/var/lib/noctalia-greeter"
        "/var/lib/flatpak"
        "/var/lib/AccountsService"
        "/var/lib/pcrlock.d"
        "/var/lib/power-profiles-daemon"
        "/var/lib/upower"
        #"/var/lib/cups"
        "/etc/NetworkManager/system-connections"
        "/root/.cache/duplicity"
        "/root/.gnupg"
        "/etc/gaze"
      ];
      files = [ # Note: As these are bind mounts, these will technically be read-only (due to modifications being atomic), unless it's a symlink
        "/etc/ssh/ssh_host_mldsa44_ed25519_key"
        "/etc/ssh/ssh_host_mldsa44_ed25519_key.pub"
        (symlink "/var/lib/systemd/pcrlock.json")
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
      ".config/libreoffice"
      ".config/mozilla/firefox"
      ".config/qBittorrent"
      ".config/qt5ct"
      ".config/qt6ct"
      ".config/Sidra"
      ".config/Signal"
      { directory = ".config/sops"; mode = "0700"; }
      ".config/tigervnc"
      ".config/umbriel"
      ".config/vlc"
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
      ".local/share/qBittorrent"
      ".local/share/tigervnc"
      ".local/share/Trash"
      ".local/share/uv"
      ".pki"
      { directory = ".ssh"; mode = "0700"; }
      ".var/app/io.github.aandrew_me.ytdn"
      ".vscode-shared"
    ];
    files = [
      (symlink ".bash_history")
      (symlink ".claude.json")
      (symlink ".config/kcalcrc")
      (symlink ".config/konsolerc")
      (symlink ".local/share/recently-used.xbel")
      (symlink ".config/kwalletrc")
    ];
  };
}