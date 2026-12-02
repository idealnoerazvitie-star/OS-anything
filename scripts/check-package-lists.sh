#!/bin/sh
# Validate package-list syntax and required base/desktop components.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$ROOT"
failed=0
checked=0
fail() { printf '[FAIL] %s\n' "$1"; failed=$((failed + 1)); }
pass() { printf '[OK] %s\n' "$1"; checked=$((checked + 1)); }
for list in config/package-lists/*.list.chroot profiles/*.list.chroot build/package-lists/*.list.chroot; do
    [ -f "$list" ] || continue
    invalid=$(awk '!/^[[:space:]]*#/ && NF && $1 !~ /^[a-z0-9][a-z0-9+.-]*$/ {print NR ":" $1}' "$list")
    duplicates=$(awk '!/^[[:space:]]*#/ && NF {print $1}' "$list" | sort | uniq -d)
    if [ -z "$invalid" ] && [ -z "$duplicates" ]; then
        pass "package-list format: $list"
    else
        [ -z "$invalid" ] || fail "invalid package entries in $list: $invalid"
        [ -z "$duplicates" ] || fail "duplicate package entries in $list: $duplicates"
    fi
done
required='live-boot live-config linux-image-686-pae systemd-sysv network-manager wpasupplicant'
for package in $required; do
    if grep -Eq "^[[:space:]]*${package}[[:space:]]*(#.*)?$" config/package-lists/base.list.chroot; then
        pass "required base package: $package"
    else
        fail "missing required base package: $package"
    fi
done
required_desktop='xserver-xorg-core openbox tint2 pcmanfm lxterminal lightdm'
for package in $required_desktop; do
    if grep -Eq "^[[:space:]]*${package}[[:space:]]*(#.*)?$" config/package-lists/desktop.list.chroot; then
        pass "required desktop package: $package"
    else
        fail "missing required desktop package: $package"
    fi
done
if cmp -s config/package-lists/desktop.list.chroot build/package-lists/desktop.list.chroot; then
    pass "mirrored desktop package lists match"
else
    fail "mirrored desktop package lists differ"
fi
printf '\nPackage-list checks: %s; failures: %s\n' "$checked" "$failed"
[ "$failed" -eq 0 ] || exit 1
