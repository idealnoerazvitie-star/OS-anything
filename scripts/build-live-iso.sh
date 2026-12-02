#!/bin/sh
set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$ROOT"

if [ "$(id -u)" -ne 0 ]; then
    echo "Run this script as root (for example: sudo sh scripts/build-live-iso.sh)." >&2
    exit 1
fi

sh scripts/check-release-prerequisites.sh
sh scripts/test-project.sh
sh scripts/check-package-resolution.sh
sh scripts/configure-live-build.sh
lb build

echo "live-build finished. Check the repository root for the generated ISO and build log."
