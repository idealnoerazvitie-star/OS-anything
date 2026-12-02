#!/bin/sh
# Resolve the default image and each optional profile against isolated Debian Bookworm i386 APT indexes.
# This script does not change the host's APT sources, package database or installed packages.
set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$ROOT"

if ! command -v apt-get >/dev/null 2>&1; then
    echo "apt-get is required for package-resolution checks." >&2
    exit 1
fi
if ! command -v awk >/dev/null 2>&1 || ! command -v mktemp >/dev/null 2>&1; then
    echo "awk and mktemp are required." >&2
    exit 1
fi
KEYRING=/usr/share/keyrings/debian-archive-keyring.gpg
if [ ! -r "$KEYRING" ]; then
    echo "Debian archive keyring is missing. Install debian-archive-keyring first." >&2
    exit 1
fi

tmp=$(mktemp -d "${TMPDIR:-/tmp}/os-anything-apt.XXXXXX")
cleanup() { rm -rf "$tmp"; }
trap cleanup EXIT HUP INT TERM
mkdir -p "$tmp/lists/partial" "$tmp/cache/archives/partial"
: > "$tmp/status"

cat > "$tmp/sources.list" <<'SOURCES'
deb [arch=i386] http://deb.debian.org/debian bookworm main
deb [arch=i386] http://deb.debian.org/debian bookworm-updates main
deb [arch=i386] http://security.debian.org/debian-security bookworm-security main
SOURCES

APT_OPTS="
-o Dir::Etc::sourcelist=$tmp/sources.list
-o Dir::Etc::sourceparts=-
-o Dir::Etc::trusted=$KEYRING
-o Dir::Etc::trustedparts=-
-o Dir::State::lists=$tmp/lists
-o Dir::State::status=$tmp/status
-o Dir::Cache=$tmp/cache
-o Dir::Cache::archives=$tmp/cache/archives
-o APT::Architecture=i386
-o APT::Architectures=i386
-o APT::Architecture-Variants=
-o Acquire::Languages=none
-o APT::Get::List-Cleanup=0
"

base_packages=$(awk '
    /^[[:space:]]*#/ || /^[[:space:]]*$/ { next }
    { print $1 }
' config/package-lists/*.list.chroot)
if [ -z "$base_packages" ]; then
    echo "No default package names were found." >&2
    exit 1
fi

echo "Updating isolated Debian Bookworm i386 package indexes..."
# shellcheck disable=SC2086
apt-get $APT_OPTS update

resolve_set() {
    label=$1
    shift
    echo "Simulating installation: $label"
    # shellcheck disable=SC2086
    if ! apt-get $APT_OPTS --simulate --no-install-recommends install "$@"; then
        echo "Package resolution failed for: $label" >&2
        return 1
    fi
}

# Intentional word splitting: package-list entries are single validated package names.
# shellcheck disable=SC2086
set -- $base_packages
resolve_set "default image" "$@"

for profile in profiles/*.list.chroot; do
    [ -f "$profile" ] || continue
    profile_packages=$(awk '
        /^[[:space:]]*#/ || /^[[:space:]]*$/ { next }
        { print $1 }
    ' "$profile")
    [ -n "$profile_packages" ] || continue
    # shellcheck disable=SC2086
    set -- $base_packages $profile_packages
    resolve_set "default image + $(basename "$profile")" "$@"
done

echo "Package resolution passed for the default image and each optional profile."
echo "This checks repository dependency resolution only; it does not install packages or build the ISO."
