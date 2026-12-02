#!/bin/sh
# Small text-based settings centre using the desktop's existing tools.
set -u
launch() {
    if command -v "$1" >/dev/null 2>&1; then
        shift
        "$@" &
    else
        echo "This settings tool is not installed. Check the optional tools profile."
        printf "Press Enter to return. "
        IFS= read -r answer || true
    fi
}
while :; do
    printf '\nOS-anything Settings\n'
    printf '1) Appearance (GTK themes and icons)\n'
    printf '2) Window manager (Openbox)\n'
    printf '3) Display settings (optional LXRandR)\n'
    printf '4) Network connections\n'
    printf '5) Audio volume (optional Pavucontrol)\n'
    printf '6) Exit\n'
    printf 'Choose an option: '
    IFS= read -r choice || exit 0
    case "$choice" in
        1) launch lxappearance lxappearance ;;
        2) launch obconf obconf ;;
        3) launch lxrandr lxrandr ;;
        4) launch nm-connection-editor nm-connection-editor ;;
        5) launch pavucontrol pavucontrol ;;
        6) exit 0 ;;
        *) echo "Invalid selection." ;;
    esac
done
