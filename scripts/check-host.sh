#!/bin/sh
set -eu

printf "%s\n" "OS-anything development environment check"
command -v dpkg >/dev/null 2>&1 || { echo "ERROR: dpkg missing; use a Debian-based build host." >&2; exit 1; }
printf "Host architecture: "; dpkg --print-architecture
if command -v live-build >/dev/null 2>&1; then
  lb --version 2>/dev/null | head -n 1 || true
else echo "live-build not installed (pipeline not ready)"; fi
echo "This check does not build or validate an OS-anything ISO."
