#!/bin/sh
# Grant the active local seat access to the HDMI DDC adapter.
set -eu
set -- /sys/class/drm/card[0-9]*-HDMI-A-1/ddc
if [ "$#" -ne 1 ] || [ ! -d "$1" ]; then
    echo "Expected one HDMI control bus" >&2
    exit 1
fi
bus=$(basename "$(readlink -f "$1")")
device="/sys/class/i2c-dev/$bus"
name=$(cat "$device/name")
case "$name" in
  ''|*[!a-zA-Z0-9._' '-]*) echo "Unsupported adapter name: $name" >&2; exit 1 ;;
esac
if [ "$(cat /sys/class/i2c-dev/*/name | grep -Fxc -- "$name")" -ne 1 ]; then
  echo "Adapter name must be unique" >&2
  exit 1
fi
echo "Enable persistent desktop access to $bus ($name)"
sudo -v
printf 'SUBSYSTEM=="i2c-dev", ATTR{name}=="%s", TAG+="uaccess"\n' "$name" |
  sudo tee /etc/udev/rules.d/71-dell-hdmi-ddc.rules
sudo udevadm control --reload-rules
sudo udevadm trigger --action=change "$device"
sudo udevadm settle
udevadm info -q property -n "/dev/$bus" | grep 'TAGS=.*uaccess'
test -w "/dev/$bus"
echo "Persistent monitor access enabled"
