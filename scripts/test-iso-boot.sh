#!/bin/sh
# Boot the live kernel/initramfs under QEMU TCG and verify the graphical
# display manager reaches systemd startup. This does not test the installer.
set -eu

if [ "$#" -ne 1 ]; then
    echo "Usage: sh scripts/test-iso-boot.sh path/to/image.iso" >&2
    exit 2
fi
ISO=$1
[ -f "$ISO" ] || { echo "ISO file not found: $ISO" >&2; exit 1; }
for tool in xorriso qemu-system-i386 timeout grep tail; do
    command -v "$tool" >/dev/null 2>&1 || {
        echo "Required boot-test tool is missing: $tool" >&2
        exit 1
    }
done

tmp=$(mktemp -d "${TMPDIR:-/tmp}/os-anything-qemu.XXXXXX")
cleanup() { rm -rf "$tmp"; }
trap cleanup EXIT HUP INT TERM

xorriso -osirrox on -indev "$ISO" -extract /live/vmlinuz "$tmp/vmlinuz" >/dev/null 2>&1
xorriso -osirrox on -indev "$ISO" -extract /live/initrd.img "$tmp/initrd.img" >/dev/null 2>&1
[ -s "$tmp/vmlinuz" ] || { echo "Could not extract live kernel from ISO." >&2; exit 1; }
[ -s "$tmp/initrd.img" ] || { echo "Could not extract live initramfs from ISO." >&2; exit 1; }

echo "Starting Debian live system in QEMU (TCG, 2 GiB RAM, PAE CPU)..."
qemu_status=0
timeout --signal=TERM --kill-after=15s 360s qemu-system-i386 \
    -machine pc,accel=tcg \
    -cpu max \
    -m 2048 \
    -smp 1 \
    -kernel "$tmp/vmlinuz" \
    -initrd "$tmp/initrd.img" \
    -append "boot=live components noeject noprompt console=ttyS0,115200n8" \
    -cdrom "$ISO" \
    -boot order=d \
    -display none \
    -serial "file:$tmp/serial.log" \
    -monitor none \
    -nic none \
    -no-reboot \
    -no-shutdown >"$tmp/qemu.log" 2>&1 || qemu_status=$?

if grep -Eiq 'Started Light Display Manager|Started lightdm\.service|Reached target Graphical Interface' "$tmp/serial.log" 2>/dev/null; then
    echo "QEMU live boot passed: systemd reached the graphical display manager."
    echo "This verifies a virtual BIOS/live-session boot path, not physical hardware or installer completion."
    exit 0
fi

echo "QEMU did not report the graphical display manager starting (QEMU status: $qemu_status)." >&2
if [ -f "$tmp/serial.log" ]; then
    echo "--- Last serial output ---" >&2
    tail -n 80 "$tmp/serial.log" >&2
fi
if [ -s "$tmp/qemu.log" ]; then
    echo "--- QEMU diagnostics ---" >&2
    cat "$tmp/qemu.log" >&2
fi
exit 1
