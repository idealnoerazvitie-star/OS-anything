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
for tool in xorriso qemu-system-i386 grep tail sleep ps; do
    command -v "$tool" >/dev/null 2>&1 || {
        echo "Required boot-test tool is missing: $tool" >&2
        exit 1
    }
done

tmp=$(mktemp -d "${TMPDIR:-/tmp}/os-anything-qemu.XXXXXX")
qemu_pid=
cleanup() {
    if [ -n "$qemu_pid" ]; then
        kill -TERM "$qemu_pid" 2>/dev/null || true
        sleep 1
        kill -KILL "$qemu_pid" 2>/dev/null || true
        wait "$qemu_pid" 2>/dev/null || true
    fi
    rm -rf "$tmp"
}
trap cleanup EXIT HUP INT TERM

xorriso -osirrox on -indev "$ISO" -extract /live/vmlinuz "$tmp/vmlinuz" >/dev/null 2>&1
xorriso -osirrox on -indev "$ISO" -extract /live/initrd.img "$tmp/initrd.img" >/dev/null 2>&1
[ -s "$tmp/vmlinuz" ] || { echo "Could not extract live kernel from ISO." >&2; exit 1; }
[ -s "$tmp/initrd.img" ] || { echo "Could not extract live initramfs from ISO." >&2; exit 1; }

echo "Starting Debian live system in QEMU (TCG, 2 GiB RAM, PAE CPU)..."
qemu-system-i386 \
    -machine pc,accel=tcg \
    -cpu max \
    -m 2048 \
    -smp 1 \
    -kernel "$tmp/vmlinuz" \
    -initrd "$tmp/initrd.img" \
    -append "boot=live components noeject noprompt systemd.show_status=1 systemd.log_target=console console=ttyS0,115200n8" \
    -cdrom "$ISO" \
    -boot order=d \
    -display none \
    -serial "file:$tmp/serial.log" \
    -monitor none \
    -nic none \
    -no-reboot \
    -no-shutdown >"$tmp/qemu.log" 2>&1 &
qemu_pid=$!

elapsed=0
qemu_status=0
booted=0
while [ "$elapsed" -lt 360 ]; do
    if grep -Eiq 'Started.*lightdm\.service|Started.*Light Display Manager|Reached target.*Graphical Interface' "$tmp/serial.log" 2>/dev/null; then
        booted=1
        break
    fi
    if ! kill -0 "$qemu_pid" 2>/dev/null || ps -o stat= -p "$qemu_pid" 2>/dev/null | grep -q '^[[:space:]]*Z'; then
        if wait "$qemu_pid"; then qemu_status=0; else qemu_status=$?; fi
        qemu_pid=
        break
    fi
    sleep 5
    elapsed=$((elapsed + 5))
done

if [ "$booted" -eq 1 ]; then
    kill -TERM "$qemu_pid" 2>/dev/null || true
    sleep 2
    kill -KILL "$qemu_pid" 2>/dev/null || true
    wait "$qemu_pid" 2>/dev/null || true
    qemu_pid=
    echo "QEMU live boot passed: systemd reached the graphical display manager after approximately $elapsed seconds."
    echo "This verifies a virtual live-kernel boot path, not the ISO bootloader, physical hardware or installer completion."
    exit 0
fi

if [ -n "$qemu_pid" ]; then
    kill -TERM "$qemu_pid" 2>/dev/null || true
    sleep 2
    kill -KILL "$qemu_pid" 2>/dev/null || true
    wait "$qemu_pid" 2>/dev/null || true
    qemu_pid=
fi

echo "QEMU did not report the graphical display manager starting (QEMU status: $qemu_status; waited ${elapsed}s)." >&2
if [ -f "$tmp/serial.log" ]; then
    echo "--- Last serial output ---" >&2
    tail -n 80 "$tmp/serial.log" >&2
fi
if [ -s "$tmp/qemu.log" ]; then
    echo "--- QEMU diagnostics ---" >&2
    cat "$tmp/qemu.log" >&2
fi
exit 1
