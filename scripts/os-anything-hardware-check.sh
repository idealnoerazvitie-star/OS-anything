#!/bin/sh
# Read-only suitability overview for the initial 686-pae image.
set -u
section() { printf '\n== %s ==\n' "$1"; }
section "Processor"
if [ -r /proc/cpuinfo ]; then
    awk -F: '/^model name[[:space:]]*:/ {sub(/^[[:space:]]+/, "", $2); print "CPU: " $2; found=1; exit} END {if (!found) print "CPU model: unavailable"}' /proc/cpuinfo
else
    echo "CPU information is unavailable."
fi
printf 'Kernel architecture: '
uname -m 2>/dev/null || echo "unknown"
section "PAE support"
if [ -r /proc/cpuinfo ] && grep -Eq '(^|[[:space:]])pae([[:space:]]|$)' /proc/cpuinfo; then
    echo "PAE flag detected."
    echo "The configured 686-pae kernel requirement appears to be met."
else
    echo "WARNING: no PAE flag was detected in /proc/cpuinfo."
    echo "The current OS-anything 686-pae image may not boot on this processor."
fi
section "Memory"
if [ -r /proc/meminfo ]; then
    awk '/^MemTotal:/ {printf "Installed memory: %.0f MiB\n", $2 / 1024; found=1} END {if (!found) print "Memory information unavailable"}' /proc/meminfo
else
    echo "Memory information is unavailable."
fi
section "Root filesystem"
if command -v df >/dev/null 2>&1; then df -h / 2>/dev/null || echo "Filesystem information unavailable."; else echo "df is not installed."; fi
section "Block devices"
if command -v lsblk >/dev/null 2>&1; then lsblk -o NAME,SIZE,TYPE,RO 2>/dev/null || lsblk 2>/dev/null || true; else echo "lsblk is not installed; install util-linux for a device overview."; fi
printf '\nThis report is informational only. It does not benchmark hardware,\n'
printf 'check every device driver, modify disks or guarantee compatibility.\n'
