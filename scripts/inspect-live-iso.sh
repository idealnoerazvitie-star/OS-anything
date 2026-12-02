#!/bin/sh
# Inspect a generated OS-anything live ISO without modifying disks or booting it.
set -eu

if [ "$#" -ne 1 ]; then
    echo "Usage: sh scripts/inspect-live-iso.sh path/to/image.iso" >&2
    exit 2
fi
ISO=$1
if [ ! -f "$ISO" ]; then
    echo "ISO file not found: $ISO" >&2
    exit 1
fi
for tool in file xorriso mount umount unsquashfs grep; do
    command -v "$tool" >/dev/null 2>&1 || {
        echo "Required inspection tool is missing: $tool" >&2
        exit 1
    }
done
if [ "$(id -u)" -ne 0 ]; then
    echo "Run ISO inspection as root so the image can be mounted read-only." >&2
    exit 1
fi

file "$ISO" | grep -qi 'ISO 9660'
tmp=$(mktemp -d "${TMPDIR:-/tmp}/os-anything-iso.XXXXXX")
cleanup() {
    if mountpoint -q "$tmp/mnt"; then umount "$tmp/mnt"; fi
    rm -rf "$tmp"
}
trap cleanup EXIT HUP INT TERM
mkdir "$tmp/mnt"

boot_report=$tmp/eltorito.txt
xorriso -indev "$ISO" -report_el_torito plain > "$boot_report" 2>&1
grep -qi 'El Torito' "$boot_report"

mount -o loop,ro "$ISO" "$tmp/mnt"
for required in live/vmlinuz live/initrd.img live/filesystem.squashfs; do
    if [ ! -f "$tmp/mnt/$required" ]; then
        echo "Missing required live-image component: $required" >&2
        exit 1
    fi
done

unsquashfs -cat "$tmp/mnt/live/filesystem.squashfs" var/lib/dpkg/status |
    grep -A 8 '^Package: debian-installer-launcher$' |
    grep -q '^Status: install ok installed$'

echo "ISO inspection passed:"
echo "- ISO9660 filesystem present"
echo "- El Torito boot record present"
echo "- Live kernel, initramfs and squashfs present"
echo "- Debian Installer desktop launcher package installed in live filesystem"
echo "This inspection does not prove that the ISO boots or that installation completes."
