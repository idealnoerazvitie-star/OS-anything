#!/bin/sh
# Boot the ISO through the virtual legacy BIOS and verify its boot menu is
# visible. This does not start or complete the installer.
set -eu

if [ "$#" -ne 1 ]; then
    echo "Usage: sh scripts/test-iso-bios-boot.sh path/to/image.iso" >&2
    exit 2
fi
ISO=$1
[ -f "$ISO" ] || { echo "ISO file not found: $ISO" >&2; exit 1; }
for tool in qemu-system-i386 socat tesseract grep sleep tail; do
    command -v "$tool" >/dev/null 2>&1 || {
        echo "Required BIOS boot-test tool is missing: $tool" >&2
        exit 1
    }
done

tmp=$(mktemp -d "/tmp/os-anything-bios-boot.XXXXXX")
qemu_pid=
cleanup() {
    if [ -n "$qemu_pid" ]; then
        printf 'quit\n' | socat -T 1 - "UNIX-CONNECT:$tmp/monitor.sock" >/dev/null 2>&1 || true
        kill -TERM "$qemu_pid" 2>/dev/null || true
        sleep 1
        kill -KILL "$qemu_pid" 2>/dev/null || true
        wait "$qemu_pid" 2>/dev/null || true
    fi
    rm -rf "$tmp"
}
trap cleanup EXIT HUP INT TERM

echo "Starting the ISO from a virtual legacy BIOS in QEMU..."
qemu-system-i386 \
    -machine pc,accel=tcg \
    -cpu max \
    -m 768 \
    -cdrom "$ISO" \
    -boot order=d,menu=on \
    -display vnc=127.0.0.1:99 \
    -monitor "unix:$tmp/monitor.sock,server=on,wait=off" \
    -serial none \
    -nic none \
    -no-reboot \
    -no-shutdown >"$tmp/qemu.log" 2>&1 &
qemu_pid=$!

elapsed=0
while [ ! -S "$tmp/monitor.sock" ] && [ "$elapsed" -lt 20 ]; do
    if ! kill -0 "$qemu_pid" 2>/dev/null; then
        break
    fi
    sleep 1
    elapsed=$((elapsed + 1))
done
[ -S "$tmp/monitor.sock" ] || {
    echo "QEMU monitor did not become ready." >&2
    cat "$tmp/qemu.log" >&2
    exit 1
}

boot_menu_seen=0
attempt=0
while [ "$attempt" -lt 7 ]; do
    attempt=$((attempt + 1))
    rm -f "$tmp/boot-screen.ppm"
    printf 'screendump %s\n' "$tmp/boot-screen.ppm" |
        socat -T 2 - "UNIX-CONNECT:$tmp/monitor.sock" >/dev/null 2>&1 || true
    if [ -s "$tmp/boot-screen.ppm" ]; then
        tesseract "$tmp/boot-screen.ppm" stdout --psm 6 2>/dev/null > "$tmp/boot-screen.txt" || true
        if grep -Eiq 'Debian|GNU/Linux|Live' "$tmp/boot-screen.txt"; then
            boot_menu_seen=1
            break
        fi
    fi
    sleep 2
done

if [ "$boot_menu_seen" -eq 1 ]; then
    echo "Legacy BIOS boot passed: QEMU displayed the Debian live boot screen."
    echo "OCR text captured from the boot screen:"
    cat "$tmp/boot-screen.txt"
    exit 0
fi

echo "Could not confirm the Debian live boot menu through the virtual BIOS." >&2
if [ -f "$tmp/boot-screen.txt" ]; then
    echo "--- OCR output ---" >&2
    cat "$tmp/boot-screen.txt" >&2
fi
echo "--- QEMU diagnostics ---" >&2
tail -n 80 "$tmp/qemu.log" >&2
exit 1
