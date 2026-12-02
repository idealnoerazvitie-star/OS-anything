#!/bin/sh
# Read-only hardware and system report. Safe to run as an ordinary user.
set -u

section() { printf '\n== %s ==\n' "$1"; }

section "OS"
if [ -r /etc/os-release ]; then
    . /etc/os-release
    printf 'Distribution: %s\n' "${PRETTY_NAME:-unknown}"
fi
printf 'Kernel: '
uname -srmo 2>/dev/null || uname -a

section "CPU"
if [ -r /proc/cpuinfo ]; then
    awk -F: '/^(model name|Processor|Hardware)[[:space:]]*:/ {gsub(/^[ \t]+/, "", $2); print $2; exit}' /proc/cpuinfo
fi
printf 'Architecture: '
uname -m

section "Memory"
if command -v free >/dev/null 2>&1; then
    free -h
elif [ -r /proc/meminfo ]; then
    grep -E '^(MemTotal|MemAvailable|SwapTotal|SwapFree):' /proc/meminfo
fi

section "Storage"
if command -v lsblk >/dev/null 2>&1; then
    lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINT 2>/dev/null || lsblk
elif [ -r /proc/partitions ]; then
    cat /proc/partitions
fi

section "PCI devices"
if command -v lspci >/dev/null 2>&1; then
    lspci 2>/dev/null || echo "Unable to read PCI device list."
else
    echo "pciutils is not installed."
fi

section "USB devices"
if command -v lsusb >/dev/null 2>&1; then
    lsusb 2>/dev/null || echo "Unable to read USB device list."
else
    echo "usbutils is not installed."
fi

section "Uptime"
if command -v uptime >/dev/null 2>&1; then uptime; else cat /proc/uptime; fi

printf '\nReport is read-only. No hardware settings were changed.\n'
