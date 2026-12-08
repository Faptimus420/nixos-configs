#!/run/current-system/sw/bin/bash

if [ "$EUID" -ne 0 ]
  then echo "This script must run as root."
  exit
fi

read -p 'Enter the PID of the systemd-inhibit process that is running the backup: ' backup_pid
while [ 1 ] ; do
   ps $backup_pid > /dev/null || { shutdown -h now ; break ; }
   sleep 10
done
