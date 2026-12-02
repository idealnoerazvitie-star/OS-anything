#!/bin/sh
# Read-only checks before starting a live-build run.
set -eu
fail=0
warn=0
check() {
    label=$1
    shift
    if "$@" >/dev/null 2>&1; then
        printf '[OK]   %s\n' "$label"
    else
        printf '[FAIL] %s\n' "$label"
        fail=$((fail + 1))
    fi
}
warning() { printf '[WARN] %s\n' "$1"; warn=$((warn + 1)); }
check "Running as root" test "$(id -u)" -eq 0
check "live-build (lb) installed" command -v lb
check "APT package tools installed" command -v apt-get
check "SHA-256 utility installed" command -v sha256sum
check "ISO inspection utility installed" command -v file
if command -v dpkg >/dev/null 2>&1; then
    if dpkg --print-architecture | grep -Eq '^(i386|amd64)$'; then
        printf '[OK]   Debian build-host architecture: %s\n' "$(dpkg --print-architecture)"
    else
        warning "Build host is not i386/amd64; cross-host live-build behavior is not validated."
    fi
else
    warning "dpkg not found; this script is intended for a Debian build host."
fi
if command -v df >/dev/null 2>&1; then
    avail=$(df -Pk . | awk 'NR==2 {print $4}')
    if [ -n "$avail" ] && [ "$avail" -ge 10485760 ]; then
        printf '[OK]   At least 10 GiB free in the repository filesystem\n'
    else
        warning "Less than 10 GiB free; live-build may run out of space."
    fi
fi
if [ -f /etc/debian_version ]; then
    printf '[INFO] Debian version: %s\n' "$(cat /etc/debian_version)"
else
    warning "Host does not appear to be Debian."
fi
printf '\nWarnings: %s; failures: %s\n' "$warn" "$fail"
if [ "$fail" -ne 0 ]; then
    echo "Resolve the failed checks before building." >&2
    exit 1
fi
echo "Prerequisite checks passed. This does not prove that packages resolve or that the ISO boots."
