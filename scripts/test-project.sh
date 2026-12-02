#!/bin/sh
# Static checks only; this does not build or boot the OS.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$ROOT"
failed=0
checked=0
for script in scripts/*.sh config/includes.chroot/usr/share/os-anything/scripts/*.sh; do
    [ -f "$script" ] || continue
    checked=$((checked + 1))
    if sh -n "$script"; then
        printf '[OK] shell syntax: %s\n' "$script"
    else
        printf '[FAIL] shell syntax: %s\n' "$script"
        failed=$((failed + 1))
    fi
done
if command -v python3 >/dev/null 2>&1; then
    for xml in config/includes.chroot/etc/skel/.config/openbox/rc.xml config/includes.chroot/etc/skel/.config/openbox/menu.xml; do
        [ -f "$xml" ] || continue
        checked=$((checked + 1))
        if python3 -c 'import sys, xml.etree.ElementTree as ET; ET.parse(sys.argv[1])' "$xml"; then
            printf '[OK] XML syntax: %s\n' "$xml"
        else
            printf '[FAIL] XML syntax: %s\n' "$xml"
            failed=$((failed + 1))
        fi
    done
else
    echo "[WARN] python3 unavailable; skipping XML checks."
fi
for list in config/package-lists/*.list.chroot profiles/*.list.chroot build/package-lists/*.list.chroot; do
    [ -f "$list" ] || continue
    checked=$((checked + 1))
    duplicates=$(awk '!/^[[:space:]]*#/ && NF {print $1}' "$list" | sort | uniq -d)
    if [ -z "$duplicates" ]; then
        printf '[OK] package list duplicate check: %s\n' "$list"
    else
        printf '[FAIL] duplicate entries in %s: %s\n' "$list" "$duplicates"
        failed=$((failed + 1))
    fi
done
printf '\nStatic checks: %s; failures: %s\n' "$checked" "$failed"
[ "$failed" -eq 0 ] || exit 1
echo "Static checks passed. No ISO build, package installation or boot test was performed."
