#!/bin/sh
set -eu
printf '%s\n' "OS-anything lightweight system snapshot"
printf '%s\n' "---------------------------------------"
printf 'Architecture: '; uname -m
printf 'Kernel: '; uname -r
if [ -r /proc/meminfo ]; then
  awk '/MemTotal:|MemAvailable:/ { printf "%s %s %s\n", $1, $2, $3 }' /proc/meminfo
fi
if [ -r /proc/uptime ]; then
  awk '{ printf "Uptime: %.1f minutes\n", $1 / 60 }' /proc/uptime
fi
if command -v systemd-analyze >/dev/null 2>&1; then
  systemd-analyze time 2>/dev/null || true
else
  echo "Boot timing: systemd-analyze is unavailable."
fi
echo "Snapshot only: no services or kernel settings are modified."
