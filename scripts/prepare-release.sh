#!/bin/sh
# Generate metadata for an already-built ISO; never uploads or publishes it.
# Optional third argument adds the exact installed-package manifest.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$ROOT"
if [ "$#" -lt 2 ] || [ "$#" -gt 3 ]; then
    echo "Usage: sh scripts/prepare-release.sh VERSION PATH_TO_ISO [INSTALLED_PACKAGES.tsv]" >&2
    exit 2
fi
version=$1
iso=$2
manifest=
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
if [ "$#" -eq 3 ]; then
    manifest=$3
    case "$manifest" in
        /*) ;;
        *) manifest="$ROOT/$manifest" ;;
    esac
    if [ ! -f "$manifest" ] || [ ! -s "$manifest" ]; then
        echo "Installed-package manifest does not exist or is empty: $manifest" >&2
        exit 1
    fi
    if ! awk -F '\t' 'NF != 3 || $1 == "" || $2 == "" || $3 == "" { bad=1 } END { exit bad }' "$manifest"; then
        echo "Installed-package manifest must contain exactly three non-empty tab-separated columns." >&2
        exit 1
    fi
    if ! awk -F '\t' '$1 == "openbox" || $1 == "openbox:all" || $1 == "openbox:i386" { found=1 } END { exit !found }' "$manifest"; then
        echo "Installed-package manifest does not contain the expected Openbox package." >&2
        exit 1
    fi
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
if [ -n "$manifest" ]; then
    cp "$manifest" "$out/INSTALLED-PACKAGES.tsv"
fi
(
    cd "$out"
    if [ -f INSTALLED-PACKAGES.tsv ]; then
        sha256sum "os-anything-$version-i386.iso" INSTALLED-PACKAGES.tsv > SHA256SUMS
    else
        sha256sum "os-anything-$version-i386.iso" > SHA256SUMS
    fi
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
    if [ -f "$out/INSTALLED-PACKAGES.tsv" ]; then
        echo "INSTALLED-PACKAGES.tsv records the exact package names, versions and architectures reported by the image's dpkg database."
    else
        echo "No exact installed-package manifest was supplied. PACKAGE-INPUTS.txt records requested package names only."
    fi
    echo "PACKAGE-INPUTS.txt records requested package names, not exact installed package versions."
    echo
    echo "Before publishing, complete the release checklist in docs/release-checklist.md."
    echo "Do not describe this image as tested unless the documented tests were actually run."
} > "$out/RELEASE-METADATA.txt"
echo "Release metadata created in $out"
echo "Review the files and complete the release checklist before distributing the ISO."
