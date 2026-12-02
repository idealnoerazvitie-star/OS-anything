#!/bin/sh
# Interactive, administrator-only Debian update helper.
set -eu
if [ "$(id -u)" -ne 0 ]; then
    echo "Administrator privileges are required. Run: sudo sh /usr/local/bin/os-anything-update" >&2
    exit 1
fi
if ! command -v apt-get >/dev/null 2>&1; then
    echo "apt-get was not found; this tool requires a Debian-based system." >&2
    exit 1
fi
echo "OS-anything will refresh package indexes and offer the normal interactive upgrade."
echo "Review the package manager's proposed changes before confirming."
apt-get update
apt-get upgrade
