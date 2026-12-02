#!/bin/sh
set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$ROOT"

if [ "$(id -u)" -ne 0 ]; then
    echo "Run this script as root (for example: sudo sh scripts/configure-live-build.sh)." >&2
    exit 1
fi

if ! command -v lb >/dev/null 2>&1; then
    echo "live-build is missing. Install it on a Debian 12 build host: apt install live-build." >&2
    exit 1
fi

mkdir -p config/package-lists

lb config \
    --mode debian \
    --distribution bookworm \
    --architectures i386 \
    --binary-images iso-hybrid \
    --archive-areas main \
    --debian-installer live \
    --bootloaders grub-pc \
    --linux-flavours 686-pae \
    --apt-recommends false

echo "Configured OS-anything for Debian 12 Bookworm i386 (686-pae)."
