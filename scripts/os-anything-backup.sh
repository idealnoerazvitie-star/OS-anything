#!/bin/sh
# Create a user-home archive. Does not need root privileges.
set -eu
if [ "$(id -u)" -eq 0 ]; then
    echo "For safety, run this backup as your normal desktop user, not root." >&2
    exit 1
fi
if [ ! -d "$HOME" ]; then
    echo "Your home directory could not be found." >&2
    exit 1
fi
printf 'Destination directory for the backup archive: '
IFS= read -r destination
if [ -z "$destination" ] || [ ! -d "$destination" ] || [ ! -w "$destination" ]; then
    echo "Please enter an existing, writable destination directory (for example, a mounted USB drive)." >&2
    exit 1
fi
destination=$(CDPATH= cd -- "$destination" && pwd -P)
home_dir=$(CDPATH= cd -- "$HOME" && pwd -P)
case "$destination/" in
    "$home_dir/"*)
        echo "Choose a destination outside your home directory (for example, a USB drive)." >&2
        exit 1
        ;;
esac
archive="$destination/os-anything-home-$(date +%Y%m%d-%H%M%S).tar.gz"
if [ -e "$archive" ]; then
    echo "The backup file already exists; refusing to overwrite it." >&2
    exit 1
fi
echo "Creating: $archive"
tar -czf "$archive" -C "$(dirname "$HOME")" "$(basename "$HOME")"
echo "Checking archive integrity..."
tar -tzf "$archive" >/dev/null
echo "Backup completed and archive listing verified."
echo "Keep a second copy somewhere safe. This tool does not encrypt the archive."
