{ ... }:

{
  system.activationScripts.nixosConfigSymlink = {
    text = ''
      REPO="/home/patrik/Projects/NixOS"

      if [ -d "$REPO" ]; then
        if [ ! -L /etc/nixos ]; then
          rm /etc/nixos
          ln -s "$REPO" /etc/nixos
        else
          echo "/etc/nixos is already a symlink to the repo" >&2
          exit 1
        fi
      else
        echo "NixOS repository not found at $REPO; skipping symlink creation" >&2
      fi
    '';
  };
}