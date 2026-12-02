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
check "debootstrap installed" command -v debootstrap
check "xorriso installed" command -v xorriso
check "squashfs-tools installed" command -v mksquashfs
check "APT package tools installed" command -v apt-get
check "SHA-256 utility installed" command -v sha256sum
check "ISO inspection utility installed" command -v file

if command -v dpkg >/dev/null 2>&1; then
    host_arch=$(dpkg --print-architecture)
    printf '[INFO] Build-host architecture: %s\n' "$host_arch"
    if [ "$host_arch" != "i386" ]; then
        if dpkg --print-foreign-architectures | grep -qx i386; then
            printf '[OK]   i386 foreign architecture is enabled on the host\n'
        else
            warning "Host is not i386 and dpkg does not list i386 as a foreign architecture. Cross-architecture live-build has not been validated."
        fi
    fi
else
    warning "dpkg not found; this script is intended for a Debian build host."
fi

if [ -r /etc/os-release ]; then
    . /etc/os-release
    printf '[INFO] Build-host OS: %s\n' "${PRETTY_NAME:-unknown}"
    if [ "${VERSION_CODENAME:-}" != "bookworm" ]; then
        warning "The documented build host is Debian 12 Bookworm; this host reports ${VERSION_CODENAME:-an unknown codename}."
    fi
else
    warning "Host does not expose /etc/os-release."
fi

if command -v lb >/dev/null 2>&1; then
    printf '[INFO] live-build: '
    lb --version 2>/dev/null | head -n 1 || true
fi
if command -v df >/dev/null 2>&1; then
    avail=$(df -Pk . | awk 'NR==2 {print $4}')
    if [ -n "$avail" ] && [ "$avail" -ge 10485760 ]; then
        printf '[OK]   At least 10 GiB free in the repository filesystem\n'
    else
        warning "Less than 10 GiB free; live-build may run out of space."
    fi
fi

printf '\nWarnings: %s; failures: %s\n' "$warn" "$fail"
if [ "$fail" -ne 0 ]; then
    echo "Resolve the failed checks before building." >&2
    exit 1
fi
echo "Prerequisite checks passed. This does not prove that packages resolve or that the ISO boots."
