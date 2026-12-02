#!/bin/sh
# Enable one optional package profile for the next live-build run.
set -eu
usage() {
    echo "Usage: sh scripts/enable-profile.sh PROFILE [--force]"
    echo "Profiles: optional-tools, web, office, media, development, audio"
}
if [ "$#" -lt 1 ] || [ "$#" -gt 2 ]; then usage >&2; exit 2; fi
profile=$1
force=${2:-}
case "$profile" in
    optional-tools|web|office|media|development|audio) ;;
    *) echo "Unknown profile: $profile" >&2; usage >&2; exit 2 ;;
esac
if [ "$force" != "" ] && [ "$force" != "--force" ]; then usage >&2; exit 2; fi
root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
source_file="$root/profiles/$profile.list.chroot"
target_dir="$root/config/package-lists"
target_file="$target_dir/$profile.list.chroot"
if [ ! -f "$source_file" ] || [ ! -d "$target_dir" ]; then
    echo "Run this script from a complete OS-anything source checkout." >&2
    exit 1
fi
if [ -e "$target_file" ] && [ "$force" != "--force" ]; then
    echo "Profile already enabled: $target_file" >&2
    echo "Use --force to replace the existing profile copy." >&2
    exit 1
fi
cp "$source_file" "$target_file"
echo "Enabled '$profile' profile for the next live-build run."
echo "To disable it, remove: config/package-lists/$profile.list.chroot"
