#!/usr/bin/env bash

# === Config ===
SRC="/home/patrik"                                # Source user
DEST="file:///media/BackupDisk/Monthly Backup/SERENDIPITY" # Destination path
MOUNT_POINT="/media/BackupDisk"
EXCLUDES=(
    "$SRC/.cache"
    "$SRC/.ccache"
    "$SRC/.gvfs"
    "$SRC/.Private"
    "$SRC/.steam/root"
    "$SRC/.var/app/*/cache"
    "$SRC/ProtonDrive"
    "$SRC/Calibre Library"
    "$SRC/.xsession-errors"
    "$SRC/.xsession-errors.old"
    "$SRC/.local/share/Trash"
    "$SRC/.config/sops"
)
DATE=$(date +%F)
export PASSPHRASE=$(< "${PASSPHRASE_FILE}")

# === Wait for NAS to become responsive (spin-up) ===
TIMEOUT=30
COUNT=0
while ! touch "$MOUNT_POINT/.nas_check" 2>/dev/null; do
    if (( COUNT >= TIMEOUT )); then
        echo "Error: NAS is mounted but not responsive after $TIMEOUT seconds."
        exit 1
    fi
    sleep 1
    ((COUNT++))
done
rm -f "$MOUNT_POINT/.nas_check"

echo "NAS is ready."

# === Build exclude options ===
EXCLUDE_ARGS=()
for path in "${EXCLUDES[@]}"; do
    EXCLUDE_ARGS+=(--exclude "$path")
done

# === Run Duplicity ===
echo "Starting Duplicity backup of /home/user to $DEST"
duplicity backup --full-if-older-than 5M --gpg-options "--cipher-algo=AES256 --s2k-digest-algo=SHA512" "${EXCLUDE_ARGS[@]}" "$SRC" "$DEST"

# === Retention: Keep last 5 backups only ===
duplicity remove-older-than 5M --force --gpg-options "--cipher-algo=AES256 --s2k-digest-algo=SHA512" "$DEST"

unset PASSPHRASE
echo "User backup completed successfully at $(date)."
