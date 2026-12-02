#!/bin/sh
# Generate metadata for an already-built ISO; never uploads or publishes it.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$ROOT"
if [ "$#" -ne 2 ]; then
    echo "Usage: sh scripts/prepare-release.sh VERSION PATH_TO_ISO" >&2
    exit 2
fi
version=$1
iso=$2
case "$version" in
    ''|*[!A-Za-z0-9._+-]*)
        echo "Version may contain only letters, digits, dot, underscore, plus and hyphen." >&2
        exit 2
        ;;
esac
case "$iso" in
    /*) ;;
    *) iso="$ROOT/$iso" ;;
esac
if [ ! -f "$iso" ] || [ ! -s "$iso" ]; then
    echo "ISO file does not exist or is empty: $iso" >&2
    exit 1
fi
for tool in sha256sum file; do
    if ! command -v "$tool" >/dev/null 2>&1; then
        echo "Required tool missing: $tool" >&2
        exit 1
    fi
done
description=$(file -b "$iso")
case "$description" in
    *ISO\ 9660*|*ISO9660*) ;;
    *)
        echo "The file utility does not identify this file as an ISO 9660 image: $description" >&2
        exit 1
        ;;
esac
out="$ROOT/releases/$version"
if [ -e "$out" ]; then
    echo "Release metadata directory already exists; refusing to overwrite: $out" >&2
    exit 1
fi
mkdir -p "$out"
cp "$iso" "$out/os-anything-$version-i386.iso"
(
    cd "$out"
    sha256sum "os-anything-$version-i386.iso" > SHA256SUMS
)
{
    echo "# OS-anything package input manifest"
    echo "# This records requested package names, not exact installed versions."
    echo "# Generated: $(date -u '+%Y-%m-%dT%H:%M:%SZ')"
    for list in config/package-lists/*.list.chroot; do
        [ -f "$list" ] || continue
        echo
        echo "## $list"
        awk '!/^[[:space:]]*#/ && NF {print $1}' "$list"
    done
} > "$out/PACKAGE-INPUTS.txt"
{
    echo "OS-anything $version"
    echo
    echo "Architecture: i386"
    echo "Base: Debian 12 Bookworm"
    echo "Kernel flavour: 686-pae (PAE-capable CPU required)"
    echo
    echo "ISO description: $description"
    echo
    echo "SHA-256:"
    cat "$out/SHA256SUMS"
    echo
    echo "Package names requested by enabled package lists are recorded in PACKAGE-INPUTS.txt."
    echo "This file is not an exact installed-package/version manifest."
    echo
    echo "Before publishing, complete the release checklist in docs/release-checklist.md."
    echo "Do not describe this image as tested unless the documented tests were actually run."
} > "$out/RELEASE-METADATA.txt"
echo "Release metadata created in $out"
echo "Review the files and complete the release checklist before distributing the ISO."
