#!/run/current-system/sw/bin/bash
MOUNT_POINT="/media/BackupDisk"
if ! mountpoint -q "$MOUNT_POINT"; then
    echo "NAS not mounted. Attempting to mount..."
    if ! mount "$MOUNT_POINT"; then
        echo "Error: Failed to mount $MOUNT_POINT"
        exit 1
    fi
fi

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

#echo "Root backup status:"
#duplicity collection-status "file:///media/BackupDisk/Monthly Backup/SERENDIPITY/root"
echo "Home backup status:"
duplicity collection-status "file:///media/BackupDisk/Monthly Backup/SERENDIPITY"
