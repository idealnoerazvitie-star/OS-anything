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
for tool in file xorriso mount umount unsquashfs grep gzip; do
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

installer_initrd=
if [ -s "$tmp/mnt/install/gtk/initrd.gz" ]; then
    installer_initrd=install/gtk/initrd.gz
elif [ -s "$tmp/mnt/install/initrd.gz" ]; then
    installer_initrd=install/initrd.gz
else
    echo "Missing Debian Installer initrd: expected install/gtk/initrd.gz or install/initrd.gz" >&2
    exit 1
fi
gzip -t "$tmp/mnt/$installer_initrd"

status_file=$tmp/dpkg-status
unsquashfs -cat "$tmp/mnt/live/filesystem.squashfs" var/lib/dpkg/status > "$status_file"
for package in debian-installer-launcher dialog menu sudo; do
    if ! grep -A 8 "^Package: $package$" "$status_file" | grep -q '^Status: install ok installed$'; then
        echo "Required package is not installed in the live image: $package" >&2
        exit 1
    fi
done

for required in \
    usr/sbin/debian-installer-launcher \
    usr/bin/su-to-root \
    usr/share/applications/debian-installer-launcher.desktop \
    usr/local/bin/os-anything-settings \
    usr/share/os-anything/scripts/os-anything-settings.sh \
    usr/share/applications/os-anything-settings.desktop \
    etc/skel/.config/openbox/rc.xml \
    etc/skel/.config/openbox/menu.xml; do
    if ! unsquashfs -cat "$tmp/mnt/live/filesystem.squashfs" "$required" >/dev/null 2>&1; then
        echo "Missing Control Centre image file: $required" >&2
        exit 1
    fi
done
unsquashfs -cat "$tmp/mnt/live/filesystem.squashfs" usr/share/os-anything/scripts/os-anything-settings.sh | grep -q 'Control Centre'
unsquashfs -cat "$tmp/mnt/live/filesystem.squashfs" etc/skel/.config/openbox/rc.xml | grep -q 'W-i'
unsquashfs -cat "$tmp/mnt/live/filesystem.squashfs" etc/skel/.config/openbox/menu.xml | grep -q 'Control Centre'
unsquashfs -cat "$tmp/mnt/live/filesystem.squashfs" etc/skel/.config/openbox/menu.xml | grep -q 'Install OS-anything'
unsquashfs -cat "$tmp/mnt/live/filesystem.squashfs" etc/skel/.config/openbox/menu.xml | grep -q 'su-to-root -X -c /usr/sbin/debian-installer-launcher'

echo "ISO inspection passed:"
echo "- ISO9660 filesystem and El Torito boot record present"
echo "- Live kernel, initramfs and squashfs present"
echo "- Debian Installer initrd present and gzip integrity check passed: $installer_initrd"
echo "- Debian Installer launcher, menu, sudo and dialog packages installed"
echo "- Debian Installer launcher executable and desktop entry present"
echo "- Openbox menu contains the explicit Install OS-anything entry"
echo "- Control Centre launcher, script, desktop entry and Openbox configuration present"
echo "- Super+I shortcut and Control Centre menu entry present"
echo "This inspection does not prove that the ISO boots or that installation completes."
