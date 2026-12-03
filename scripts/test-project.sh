#!/bin/sh
# Static and safe smoke checks; this does not build or boot the OS.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$ROOT"
failed=0
checked=0
fail() { printf '[FAIL] %s\n' "$1"; failed=$((failed + 1)); }
pass() { printf '[OK] %s\n' "$1"; checked=$((checked + 1)); }

for script in scripts/*.sh config/includes.chroot/usr/share/os-anything/scripts/*.sh; do
    [ -f "$script" ] || continue
    if sh -n "$script"; then pass "shell syntax: $script"; else fail "shell syntax: $script"; fi
done

if sh scripts/check-package-lists.sh; then pass "package-list validation"; else fail "package-list validation"; fi

if command -v python3 >/dev/null 2>&1; then
    for xml in config/includes.chroot/etc/skel/.config/openbox/rc.xml config/includes.chroot/etc/skel/.config/openbox/menu.xml; do
        [ -f "$xml" ] || continue
        if python3 -c 'import sys, xml.etree.ElementTree as ET; ET.parse(sys.argv[1])' "$xml"; then pass "XML syntax: $xml"; else fail "XML syntax: $xml"; fi
    done
    if python3 - <<'PY'
import configparser
from pathlib import Path
import shlex
root = Path(".")
errors = []
for desktop in sorted(Path("config/includes.chroot/usr/share/applications").glob("*.desktop")):
    parser = configparser.ConfigParser(interpolation=None, strict=False)
    try:
        parser.read(desktop, encoding="utf-8")
        entry = parser["Desktop Entry"]
        for key in ("Type", "Name", "Exec"):
            if not entry.get(key, "").strip():
                errors.append(f"{desktop}: missing {key}")
        argv = shlex.split(entry.get("Exec", ""))
        for token in argv:
            if token.startswith("/usr/local/bin/os-anything-"):
                target = root / "config/includes.chroot" / token.lstrip("/")
                if not target.is_file():
                    errors.append(f"{desktop}: missing launcher {token}")
    except Exception as exc:
        errors.append(f"{desktop}: {exc}")
if errors:
    print("\n".join(errors))
    raise SystemExit(1)
print("Desktop entry metadata and launcher paths are valid.")
PY
    then pass "desktop entry metadata and launcher paths"; else fail "desktop entry validation"; fi
if python3 -m py_compile scripts/build-manual-pdf.py; then
    pass "manual PDF builder Python syntax"
else
    fail "manual PDF builder Python syntax"
fi
manual_chapters=$(grep -hE '^## [0-9]+\.' docs/manual/part-*.md | wc -l | tr -d ' ')
if [ "$manual_chapters" -eq 62 ]; then
    pass "manual contains all 62 chapters"
else
    fail "manual chapter count is not 62 ($manual_chapters)"
fi

else
    echo "[WARN] python3 unavailable; skipping XML and desktop-entry checks."
fi

if grep -q 'qemu-system-x86' .github/workflows/build-iso.yml && grep -q 'scripts/test-iso-boot.sh' .github/workflows/build-iso.yml; then
    pass "ISO build workflow runs the QEMU boot smoke test"
else
    fail "ISO build workflow is missing the QEMU boot smoke test"
fi
if grep -q 'Reached target.*Graphical Interface' scripts/test-iso-boot.sh && grep -q 'Started.*lightdm' scripts/test-iso-boot.sh; then
    pass "QEMU smoke test checks graphical login startup markers"
else
    fail "QEMU smoke test is missing LightDM or graphical target markers"
fi

settings_output=$(sh scripts/os-anything-settings.sh --list)
for option in appearance windows display keyboard desktop panel shortcuts startup network audio report hardware software updates backup recovery exit; do
    if printf '%s\n' "$settings_output" | grep -q "^$option|"; then
        pass "Control Centre menu option: $option"
    else
        fail "Control Centre menu option missing: $option"
    fi
done

fallback_status=0
fallback_output=$(printf '%s\n' 17 | sh scripts/os-anything-settings.sh --text 2>&1) || fallback_status=$?
if [ "$fallback_status" -eq 0 ] && printf '%s\n' "$fallback_output" | grep -q "OS-anything Control Centre" && printf '%s\n' "$fallback_output" | grep -q "Close Control Centre"; then
    pass "Control Centre plain-text fallback opens and exits"
else
    fail "Control Centre plain-text fallback did not complete"
fi

if cmp -s scripts/os-anything-settings.sh config/includes.chroot/usr/share/os-anything/scripts/os-anything-settings.sh; then
    pass "source and installed Control Centre scripts match"
else
    fail "source and installed Control Centre scripts differ"
fi
if grep -q '^dialogif grep -q '^lxinput$' profiles/optional-tools.list.chroot; then
    pass "optional keyboard and mouse settings package is listed"
else
    fail "optional keyboard and mouse settings package is missing"
fi

if command -v mktemp >/dev/null 2>&1; then
    profile_test_dir=$(mktemp -d "/tmp/os-anything-profile-test.XXXXXX")
    mkdir -p "$profile_test_dir/scripts" "$profile_test_dir/profiles" "$profile_test_dir/config/package-lists"
    cp scripts/enable-profile.sh "$profile_test_dir/scripts/enable-profile.sh"
    cp profiles/audio.list.chroot "$profile_test_dir/profiles/audio.list.chroot"
    if (cd "$profile_test_dir" && sh scripts/enable-profile.sh audio >/dev/null); then
        if cmp -s "$profile_test_dir/profiles/audio.list.chroot" "$profile_test_dir/config/package-lists/audio.list.chroot"; then
            pass "optional profile enable helper copies the audio profile"
        else
            fail "optional profile enable helper copied incorrect content"
        fi
    else
        fail "optional profile enable helper failed"
    fi
    if (cd "$profile_test_dir" && sh scripts/enable-profile.sh audio >/dev/null 2>&1); then
        fail "optional profile enable helper overwrote an existing profile without --force"
    else
        pass "optional profile enable helper protects existing profile configuration"
    fi
    rm -rf "$profile_test_dir"
else
    echo "[WARN] mktemp unavailable; skipping isolated profile-helper tests."
fi

if [ -f scripts/os-anything-hardware-check.sh ]; then
    hardware_status=0
    hardware_output=$(sh scripts/os-anything-hardware-check.sh 2>&1) || hardware_status=$?
    if [ "$hardware_status" -eq 0 ] && printf '%s\n' "$hardware_output" | grep -q "PAE"; then pass "hardware check runs and reports PAE status"; else fail "hardware check execution or PAE output"; fi
else
    fail "hardware check script is missing"
fi

printf '\nStatic and smoke checks: %s; failures: %s\n' "$checked" "$failed"
[ "$failed" -eq 0 ] || exit 1
echo "Checks passed. No ISO build, package installation, partition change or boot test was performed."
 config/package-lists/desktop.list.chroot; then
    pass "dialog menu dependency is included in desktop image"
else
    fail "dialog menu dependency is missing from desktop image"
fi

if grep -q 'key="W-i"' config/includes.chroot/etc/skel/.config/openbox/rc.xml; then
    pass "Control Centre Super+I keyboard shortcut is configured"
else
    fail "Control Centre Super+I keyboard shortcut is missing"
fi
if grep -q 'label="Control Centre"' config/includes.chroot/etc/skel/.config/openbox/menu.xml; then
    pass "Control Centre is present in the Openbox application menu"
else
    fail "Control Centre is missing from the Openbox application menu"
fi
if [ -f config/includes.chroot/usr/share/applications/os-anything-settings.desktop ] &&
   grep -q '^Name=OS-anything Control Centreif grep -q '^lxinput$' profiles/optional-tools.list.chroot; then
    pass "optional keyboard and mouse settings package is listed"
else
    fail "optional keyboard and mouse settings package is missing"
fi

if command -v mktemp >/dev/null 2>&1; then
    profile_test_dir=$(mktemp -d "/tmp/os-anything-profile-test.XXXXXX")
    mkdir -p "$profile_test_dir/scripts" "$profile_test_dir/profiles" "$profile_test_dir/config/package-lists"
    cp scripts/enable-profile.sh "$profile_test_dir/scripts/enable-profile.sh"
    cp profiles/audio.list.chroot "$profile_test_dir/profiles/audio.list.chroot"
    if (cd "$profile_test_dir" && sh scripts/enable-profile.sh audio >/dev/null); then
        if cmp -s "$profile_test_dir/profiles/audio.list.chroot" "$profile_test_dir/config/package-lists/audio.list.chroot"; then
            pass "optional profile enable helper copies the audio profile"
        else
            fail "optional profile enable helper copied incorrect content"
        fi
    else
        fail "optional profile enable helper failed"
    fi
    if (cd "$profile_test_dir" && sh scripts/enable-profile.sh audio >/dev/null 2>&1); then
        fail "optional profile enable helper overwrote an existing profile without --force"
    else
        pass "optional profile enable helper protects existing profile configuration"
    fi
    rm -rf "$profile_test_dir"
else
    echo "[WARN] mktemp unavailable; skipping isolated profile-helper tests."
fi

if [ -f scripts/os-anything-hardware-check.sh ]; then
    hardware_status=0
    hardware_output=$(sh scripts/os-anything-hardware-check.sh 2>&1) || hardware_status=$?
    if [ "$hardware_status" -eq 0 ] && printf '%s\n' "$hardware_output" | grep -q "PAE"; then pass "hardware check runs and reports PAE status"; else fail "hardware check execution or PAE output"; fi
else
    fail "hardware check script is missing"
fi

printf '\nStatic and smoke checks: %s; failures: %s\n' "$checked" "$failed"
[ "$failed" -eq 0 ] || exit 1
echo "Checks passed. No ISO build, package installation, partition change or boot test was performed."
 config/includes.chroot/usr/share/applications/os-anything-settings.desktop &&
   grep -q '^Exec=lxterminal -e sh /usr/local/bin/os-anything-settingsif grep -q '^lxinput$' profiles/optional-tools.list.chroot; then
    pass "optional keyboard and mouse settings package is listed"
else
    fail "optional keyboard and mouse settings package is missing"
fi

if command -v mktemp >/dev/null 2>&1; then
    profile_test_dir=$(mktemp -d "/tmp/os-anything-profile-test.XXXXXX")
    mkdir -p "$profile_test_dir/scripts" "$profile_test_dir/profiles" "$profile_test_dir/config/package-lists"
    cp scripts/enable-profile.sh "$profile_test_dir/scripts/enable-profile.sh"
    cp profiles/audio.list.chroot "$profile_test_dir/profiles/audio.list.chroot"
    if (cd "$profile_test_dir" && sh scripts/enable-profile.sh audio >/dev/null); then
        if cmp -s "$profile_test_dir/profiles/audio.list.chroot" "$profile_test_dir/config/package-lists/audio.list.chroot"; then
            pass "optional profile enable helper copies the audio profile"
        else
            fail "optional profile enable helper copied incorrect content"
        fi
    else
        fail "optional profile enable helper failed"
    fi
    if (cd "$profile_test_dir" && sh scripts/enable-profile.sh audio >/dev/null 2>&1); then
        fail "optional profile enable helper overwrote an existing profile without --force"
    else
        pass "optional profile enable helper protects existing profile configuration"
    fi
    rm -rf "$profile_test_dir"
else
    echo "[WARN] mktemp unavailable; skipping isolated profile-helper tests."
fi

if [ -f scripts/os-anything-hardware-check.sh ]; then
    hardware_status=0
    hardware_output=$(sh scripts/os-anything-hardware-check.sh 2>&1) || hardware_status=$?
    if [ "$hardware_status" -eq 0 ] && printf '%s\n' "$hardware_output" | grep -q "PAE"; then pass "hardware check runs and reports PAE status"; else fail "hardware check execution or PAE output"; fi
else
    fail "hardware check script is missing"
fi

printf '\nStatic and smoke checks: %s; failures: %s\n' "$checked" "$failed"
[ "$failed" -eq 0 ] || exit 1
echo "Checks passed. No ISO build, package installation, partition change or boot test was performed."
 config/includes.chroot/usr/share/applications/os-anything-settings.desktop; then
    pass "Control Centre desktop application entry is configured"
else
    fail "Control Centre desktop application entry is missing or invalid"
fi
if grep -q '^pipewire-audioif grep -q '^lxinput$' profiles/optional-tools.list.chroot; then
    pass "optional keyboard and mouse settings package is listed"
else
    fail "optional keyboard and mouse settings package is missing"
fi

if command -v mktemp >/dev/null 2>&1; then
    profile_test_dir=$(mktemp -d "/tmp/os-anything-profile-test.XXXXXX")
    mkdir -p "$profile_test_dir/scripts" "$profile_test_dir/profiles" "$profile_test_dir/config/package-lists"
    cp scripts/enable-profile.sh "$profile_test_dir/scripts/enable-profile.sh"
    cp profiles/audio.list.chroot "$profile_test_dir/profiles/audio.list.chroot"
    if (cd "$profile_test_dir" && sh scripts/enable-profile.sh audio >/dev/null); then
        if cmp -s "$profile_test_dir/profiles/audio.list.chroot" "$profile_test_dir/config/package-lists/audio.list.chroot"; then
            pass "optional profile enable helper copies the audio profile"
        else
            fail "optional profile enable helper copied incorrect content"
        fi
    else
        fail "optional profile enable helper failed"
    fi
    if (cd "$profile_test_dir" && sh scripts/enable-profile.sh audio >/dev/null 2>&1); then
        fail "optional profile enable helper overwrote an existing profile without --force"
    else
        pass "optional profile enable helper protects existing profile configuration"
    fi
    rm -rf "$profile_test_dir"
else
    echo "[WARN] mktemp unavailable; skipping isolated profile-helper tests."
fi

if [ -f scripts/os-anything-hardware-check.sh ]; then
    hardware_status=0
    hardware_output=$(sh scripts/os-anything-hardware-check.sh 2>&1) || hardware_status=$?
    if [ "$hardware_status" -eq 0 ] && printf '%s\n' "$hardware_output" | grep -q "PAE"; then pass "hardware check runs and reports PAE status"; else fail "hardware check execution or PAE output"; fi
else
    fail "hardware check script is missing"
fi

printf '\nStatic and smoke checks: %s; failures: %s\n' "$checked" "$failed"
[ "$failed" -eq 0 ] || exit 1
echo "Checks passed. No ISO build, package installation, partition change or boot test was performed."
 profiles/audio.list.chroot &&
   grep -q '^pipewire-pulseif grep -q '^lxinput$' profiles/optional-tools.list.chroot; then
    pass "optional keyboard and mouse settings package is listed"
else
    fail "optional keyboard and mouse settings package is missing"
fi

if command -v mktemp >/dev/null 2>&1; then
    profile_test_dir=$(mktemp -d "/tmp/os-anything-profile-test.XXXXXX")
    mkdir -p "$profile_test_dir/scripts" "$profile_test_dir/profiles" "$profile_test_dir/config/package-lists"
    cp scripts/enable-profile.sh "$profile_test_dir/scripts/enable-profile.sh"
    cp profiles/audio.list.chroot "$profile_test_dir/profiles/audio.list.chroot"
    if (cd "$profile_test_dir" && sh scripts/enable-profile.sh audio >/dev/null); then
        if cmp -s "$profile_test_dir/profiles/audio.list.chroot" "$profile_test_dir/config/package-lists/audio.list.chroot"; then
            pass "optional profile enable helper copies the audio profile"
        else
            fail "optional profile enable helper copied incorrect content"
        fi
    else
        fail "optional profile enable helper failed"
    fi
    if (cd "$profile_test_dir" && sh scripts/enable-profile.sh audio >/dev/null 2>&1); then
        fail "optional profile enable helper overwrote an existing profile without --force"
    else
        pass "optional profile enable helper protects existing profile configuration"
    fi
    rm -rf "$profile_test_dir"
else
    echo "[WARN] mktemp unavailable; skipping isolated profile-helper tests."
fi

if [ -f scripts/os-anything-hardware-check.sh ]; then
    hardware_status=0
    hardware_output=$(sh scripts/os-anything-hardware-check.sh 2>&1) || hardware_status=$?
    if [ "$hardware_status" -eq 0 ] && printf '%s\n' "$hardware_output" | grep -q "PAE"; then pass "hardware check runs and reports PAE status"; else fail "hardware check execution or PAE output"; fi
else
    fail "hardware check script is missing"
fi

printf '\nStatic and smoke checks: %s; failures: %s\n' "$checked" "$failed"
[ "$failed" -eq 0 ] || exit 1
echo "Checks passed. No ISO build, package installation, partition change or boot test was performed."
 profiles/audio.list.chroot &&
   grep -q '^wireplumberif grep -q '^lxinput$' profiles/optional-tools.list.chroot; then
    pass "optional keyboard and mouse settings package is listed"
else
    fail "optional keyboard and mouse settings package is missing"
fi

if command -v mktemp >/dev/null 2>&1; then
    profile_test_dir=$(mktemp -d "/tmp/os-anything-profile-test.XXXXXX")
    mkdir -p "$profile_test_dir/scripts" "$profile_test_dir/profiles" "$profile_test_dir/config/package-lists"
    cp scripts/enable-profile.sh "$profile_test_dir/scripts/enable-profile.sh"
    cp profiles/audio.list.chroot "$profile_test_dir/profiles/audio.list.chroot"
    if (cd "$profile_test_dir" && sh scripts/enable-profile.sh audio >/dev/null); then
        if cmp -s "$profile_test_dir/profiles/audio.list.chroot" "$profile_test_dir/config/package-lists/audio.list.chroot"; then
            pass "optional profile enable helper copies the audio profile"
        else
            fail "optional profile enable helper copied incorrect content"
        fi
    else
        fail "optional profile enable helper failed"
    fi
    if (cd "$profile_test_dir" && sh scripts/enable-profile.sh audio >/dev/null 2>&1); then
        fail "optional profile enable helper overwrote an existing profile without --force"
    else
        pass "optional profile enable helper protects existing profile configuration"
    fi
    rm -rf "$profile_test_dir"
else
    echo "[WARN] mktemp unavailable; skipping isolated profile-helper tests."
fi

if [ -f scripts/os-anything-hardware-check.sh ]; then
    hardware_status=0
    hardware_output=$(sh scripts/os-anything-hardware-check.sh 2>&1) || hardware_status=$?
    if [ "$hardware_status" -eq 0 ] && printf '%s\n' "$hardware_output" | grep -q "PAE"; then pass "hardware check runs and reports PAE status"; else fail "hardware check execution or PAE output"; fi
else
    fail "hardware check script is missing"
fi

printf '\nStatic and smoke checks: %s; failures: %s\n' "$checked" "$failed"
[ "$failed" -eq 0 ] || exit 1
echo "Checks passed. No ISO build, package installation, partition change or boot test was performed."
 profiles/audio.list.chroot &&
   grep -q '^pavucontrolif grep -q '^lxinput$' profiles/optional-tools.list.chroot; then
    pass "optional keyboard and mouse settings package is listed"
else
    fail "optional keyboard and mouse settings package is missing"
fi

if command -v mktemp >/dev/null 2>&1; then
    profile_test_dir=$(mktemp -d "/tmp/os-anything-profile-test.XXXXXX")
    mkdir -p "$profile_test_dir/scripts" "$profile_test_dir/profiles" "$profile_test_dir/config/package-lists"
    cp scripts/enable-profile.sh "$profile_test_dir/scripts/enable-profile.sh"
    cp profiles/audio.list.chroot "$profile_test_dir/profiles/audio.list.chroot"
    if (cd "$profile_test_dir" && sh scripts/enable-profile.sh audio >/dev/null); then
        if cmp -s "$profile_test_dir/profiles/audio.list.chroot" "$profile_test_dir/config/package-lists/audio.list.chroot"; then
            pass "optional profile enable helper copies the audio profile"
        else
            fail "optional profile enable helper copied incorrect content"
        fi
    else
        fail "optional profile enable helper failed"
    fi
    if (cd "$profile_test_dir" && sh scripts/enable-profile.sh audio >/dev/null 2>&1); then
        fail "optional profile enable helper overwrote an existing profile without --force"
    else
        pass "optional profile enable helper protects existing profile configuration"
    fi
    rm -rf "$profile_test_dir"
else
    echo "[WARN] mktemp unavailable; skipping isolated profile-helper tests."
fi

if [ -f scripts/os-anything-hardware-check.sh ]; then
    hardware_status=0
    hardware_output=$(sh scripts/os-anything-hardware-check.sh 2>&1) || hardware_status=$?
    if [ "$hardware_status" -eq 0 ] && printf '%s\n' "$hardware_output" | grep -q "PAE"; then pass "hardware check runs and reports PAE status"; else fail "hardware check execution or PAE output"; fi
else
    fail "hardware check script is missing"
fi

printf '\nStatic and smoke checks: %s; failures: %s\n' "$checked" "$failed"
[ "$failed" -eq 0 ] || exit 1
echo "Checks passed. No ISO build, package installation, partition change or boot test was performed."
 profiles/audio.list.chroot; then
    pass "optional PipeWire audio profile includes its complete desktop stack"
else
    fail "optional PipeWire audio profile is incomplete"
fi
if grep -q 'command -v pavucontrol' scripts/os-anything-settings.sh &&
   grep -q 'command -v alsamixer' scripts/os-anything-settings.sh; then
    pass "Control Centre supports graphical and terminal audio mixer fallbacks"
else
    fail "Control Centre audio mixer fallback logic is missing"
fi
if grep -q '^lxinput$' profiles/optional-tools.list.chroot; then
    pass "optional keyboard and mouse settings package is listed"
else
    fail "optional keyboard and mouse settings package is missing"
fi

if command -v mktemp >/dev/null 2>&1; then
    profile_test_dir=$(mktemp -d "/tmp/os-anything-profile-test.XXXXXX")
    mkdir -p "$profile_test_dir/scripts" "$profile_test_dir/profiles" "$profile_test_dir/config/package-lists"
    cp scripts/enable-profile.sh "$profile_test_dir/scripts/enable-profile.sh"
    cp profiles/audio.list.chroot "$profile_test_dir/profiles/audio.list.chroot"
    if (cd "$profile_test_dir" && sh scripts/enable-profile.sh audio >/dev/null); then
        if cmp -s "$profile_test_dir/profiles/audio.list.chroot" "$profile_test_dir/config/package-lists/audio.list.chroot"; then
            pass "optional profile enable helper copies the audio profile"
        else
            fail "optional profile enable helper copied incorrect content"
        fi
    else
        fail "optional profile enable helper failed"
    fi
    if (cd "$profile_test_dir" && sh scripts/enable-profile.sh audio >/dev/null 2>&1); then
        fail "optional profile enable helper overwrote an existing profile without --force"
    else
        pass "optional profile enable helper protects existing profile configuration"
    fi
    rm -rf "$profile_test_dir"
else
    echo "[WARN] mktemp unavailable; skipping isolated profile-helper tests."
fi

if [ -f scripts/os-anything-hardware-check.sh ]; then
    hardware_status=0
    hardware_output=$(sh scripts/os-anything-hardware-check.sh 2>&1) || hardware_status=$?
    if [ "$hardware_status" -eq 0 ] && printf '%s\n' "$hardware_output" | grep -q "PAE"; then pass "hardware check runs and reports PAE status"; else fail "hardware check execution or PAE output"; fi
else
    fail "hardware check script is missing"
fi

printf '\nStatic and smoke checks: %s; failures: %s\n' "$checked" "$failed"
[ "$failed" -eq 0 ] || exit 1
echo "Checks passed. No ISO build, package installation, partition change or boot test was performed."
