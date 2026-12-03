#!/bin/sh
# Lightweight OS-anything Control Centre. Uses dialog when available and
# falls back to a plain terminal menu; optional tools are detected at runtime.
set -u

TITLE="OS-anything Control Centre"
SCRIPT_DIR="/usr/share/os-anything/scripts"
USER_CONFIG="${HOME:-}/.config"

show_options() {
    cat <<'OPTIONS'
appearance|Appearance and GTK themes
windows|Window manager
display|Display and resolution (optional)
keyboard|Keyboard and mouse (optional)
desktop|Desktop and wallpaper
panel|Panel appearance
shortcuts|Keyboard shortcuts
startup|Startup applications
network|Network connections
audio|Audio mixer
report|System information
hardware|Hardware compatibility
software|Software manager (optional)
updates|System updates
backup|Back up home folder
recovery|Read-only recovery diagnostics
exit|Close Control Centre
OPTIONS
}

if [ "${1:-}" = "--list" ]; then
    show_options
    exit 0
fi
FORCE_TEXT=0
[ "${1:-}" = "--text" ] && FORCE_TEXT=1

message() {
    printf '\n%s\n' "$1"
    printf 'Press Enter to return. '
    IFS= read -r _answer || true
}

launch_gui() {
    app=$1
    shift
    if command -v "$app" >/dev/null 2>&1; then
        "$@" >/dev/null 2>&1 &
    else
        message "$app is not installed. Check the optional tools profile or install the matching Debian package."
    fi
}

open_config() {
    file=$1
    if ! command -v mousepad >/dev/null 2>&1; then
        message "Mousepad is not installed. You can edit this file with another text editor: $file"
        return
    fi
    if [ ! -f "$file" ]; then
        message "Configuration file not found: $file"
        return
    fi
    mousepad "$file" >/dev/null 2>&1 &
}

run_script() {
    target=$1
    if [ -x "$target" ]; then
        "$target"
    elif [ -f "$target" ]; then
        sh "$target"
    else
        message "The requested OS-anything utility is not installed: $target"
    fi
}

choose_fallback() {
    printf '\n%s\n' "$TITLE" >&2
    printf '%s\n' '----------------------------------------' >&2
    awk -F '|' '{printf "%2d) %s\n", NR, $2}' >&2 <<EOF
$(show_options)
EOF
    IFS= read -r answer || exit 0
    case "$answer" in
        1) printf '%s\n' appearance ;;
        2) printf '%s\n' windows ;;
        3) printf '%s\n' display ;;
        4) printf '%s\n' keyboard ;;
        5) printf '%s\n' desktop ;;
        6) printf '%s\n' panel ;;
        7) printf '%s\n' shortcuts ;;
        8) printf '%s\n' startup ;;
        9) printf '%s\n' network ;;
        10) printf '%s\n' audio ;;
        11) printf '%s\n' report ;;
        12) printf '%s\n' hardware ;;
        13) printf '%s\n' software ;;
        14) printf '%s\n' updates ;;
        15) printf '%s\n' backup ;;
        16) printf '%s\n' recovery ;;
        17) printf '%s\n' exit ;;
        *) printf '%s\n' invalid ;;
    esac
}

while :; do
    if [ "$FORCE_TEXT" -eq 0 ] && command -v dialog >/dev/null 2>&1; then
        choice=$(dialog --clear --backtitle "OS-anything · Settings" --title "$TITLE" \
            --menu "Choose a category. Optional tools are identified in their descriptions." \
            22 72 17 \
            appearance "Appearance and GTK themes" \
            windows "Window manager" \
            display "Display and resolution (optional)" \
            keyboard "Keyboard and mouse (optional)" \
            desktop "Desktop and wallpaper" \
            panel "Panel appearance" \
            shortcuts "Keyboard shortcuts" \
            startup "Startup applications" \
            network "Network connections" \
            audio "Audio mixer" \
            report "System information" \
            hardware "Hardware compatibility" \
            software "Software manager (optional)" \
            updates "System updates" \
            backup "Back up home folder" \
            recovery "Read-only recovery diagnostics" \
            exit "Close Control Centre" 3>&1 1>&2 2>&3) || exit 0
    else
        choice=$(choose_fallback)
    fi

    case "$choice" in
        appearance) launch_gui lxappearance lxappearance ;;
        windows) launch_gui obconf obconf ;;
        display) launch_gui lxrandr lxrandr ;;
        keyboard) launch_gui lxinput lxinput ;;
        desktop) launch_gui pcmanfm pcmanfm --desktop-pref ;;
        panel) open_config "$USER_CONFIG/tint2/tint2rc" ;;
        shortcuts) open_config "$USER_CONFIG/openbox/rc.xml" ;;
        startup) open_config "$USER_CONFIG/openbox/autostart" ;;
        network) launch_gui nm-connection-editor nm-connection-editor ;;
        audio)
            if command -v pavucontrol >/dev/null 2>&1; then
                launch_gui pavucontrol pavucontrol
            elif command -v alsamixer >/dev/null 2>&1; then
                alsamixer
            else
                message "No audio mixer is installed. Check alsa-utils or enable the optional audio profile."
            fi
            ;;
        report) run_script /usr/local/bin/os-anything-system-report ;;
        hardware) run_script /usr/local/bin/os-anything-hardware-check ;;
        software) run_script /usr/local/bin/os-anything-software ;;
        updates)
            if command -v sudo >/dev/null 2>&1; then
                sudo sh /usr/local/bin/os-anything-update
            else
                message "sudo is not installed; system updates cannot be started from this session."
            fi
            ;;
        backup) run_script "$SCRIPT_DIR/os-anything-backup.sh" ;;
        recovery) run_script "$SCRIPT_DIR/os-anything-recovery.sh" ;;
        exit) exit 0 ;;
        *) message "Invalid menu selection." ;;
    esac
done
