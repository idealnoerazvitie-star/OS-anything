#!/bin/sh
# Read-only diagnostics; this script does not modify the system.
set -u
section() { printf '\n== %s ==\n' "$1"; }
section "Filesystem space"
df -h 2>/dev/null || true
section "Block devices"
if command -v lsblk >/dev/null 2>&1; then lsblk -f 2>/dev/null || lsblk; else echo "lsblk is not installed."; fi
section "Failed systemd units"
if command -v systemctl >/dev/null 2>&1; then systemctl --failed --no-pager 2>&1 || true; else echo "systemctl is not available."; fi
section "Recent warnings (current boot)"
if command -v journalctl >/dev/null 2>&1; then journalctl -b -p warning --no-pager -n 40 2>&1 || echo "Journal is unavailable or permission was denied."; else echo "journalctl is not installed."; fi
section "Network status"
if command -v ip >/dev/null 2>&1; then ip -brief address 2>/dev/null || ip address; else echo "iproute2 is not installed."; fi
printf '\nDiagnostics are read-only. No repairs or disk changes were performed.\n'
