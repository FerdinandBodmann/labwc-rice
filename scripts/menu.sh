#!/usr/bin/env bash
# Ultimate MangoWM Rice - application/action menu
# Application/action menu. Bound to Super+Escape and Super+middle-click;
# can also be run directly as `menu`.

set -u

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
term="${MENU_TERMINAL:-ghostty}"
filemgr="${MENU_FILEMANAGER:-ski}"
browser="${MENU_BROWSER:-com.microsoft.Edge}"
editor="${MENU_EDITOR:-code}"

if ! command -v fuzzel >/dev/null 2>&1; then
    echo "menu: fuzzel is required" >&2
    exit 1
fi

# fuzzel --dmenu returns the selected line, not an index, so labels carry a
# stable numeric prefix and are stripped before the case statement.
choice="$(printf '%s\n' \
    '1 Terminal' \
    '2 File Manager' \
    '3 Web Browser' \
    '4 Text Editor' \
    '5 Application Launcher' \
    '6 Audio Settings' \
    '7 Network Settings' \
    '8 Bluetooth' \
    '9 Screenshot (region)' \
    '10 Set Wallpaper...' \
    '11 Random Wallpaper' \
    '12 Lock Screen' \
    '13 Reload Mango' \
    '14 Quit Mango' \
    | fuzzel --dmenu --prompt='Menu > ')" || exit 0

[ -z "$choice" ] && exit 0
choice="${choice%% *}"

case "$choice" in
    1) exec "$term" ;;
    2) exec "$filemgr" ;;
    3) exec "$browser" ;;
    4) exec "$editor" ;;
    5) exec fuzzel ;;
    6) exec pavucontrol ;;
    7) exec nm-connection-editor ;;
    8) exec blueman-manager ;;
    9)
        if [ -x "$script_dir/screenshot" ]; then
            exec "$script_dir/screenshot"
        fi
        exec "$script_dir/screenshot.sh" ;;
    10) exec waypaper ;;
    11) exec waypaper --random ;;
    12) exec swaylock -f ;;
    13) exec mmsg dispatch reload_config ;;
    14) exec mmsg dispatch quit ;;
esac
