#!/usr/bin/env bash
# Ultimate MangoWM Rice - Mango compositor theme switcher
#
# Usage:
#   theme-switcher              list available themes
#   theme-switcher --list       same as above
#   theme-switcher <name>       apply ~/.config/mango/themes/<name>.conf

set -euo pipefail

config_dir="${XDG_CONFIG_HOME:-$HOME/.config}/mango"
themes_dir="$config_dir/themes"
target="$config_dir/theme.conf"

list_themes() {
    if [ ! -d "$themes_dir" ]; then
        echo "theme-switcher: no themes directory at $themes_dir" >&2
        return 1
    fi

    echo "Available Mango themes:"
    local file name marker selected=""
    if [ -f "$target" ]; then
        selected="$(sed -n 's/^source_optional=.*themes\/\([^/]*\)\.conf$/\1/p' "$target" | head -n 1)"
    fi
    for file in "$themes_dir"/*.conf; do
        [ -f "$file" ] || continue
        name="$(basename "$file" .conf)"
        marker="  "
        [ "$name" = "$selected" ] && marker="* "
        printf '%s%s\n' "$marker" "$name"
    done
    [ -z "$selected" ] || echo "Current: $selected"
}

case "${1:-}" in
    -h|--help)
        sed -n '2,7p' "${BASH_SOURCE[0]}" | sed 's/^# \?//'
        exit 0
        ;;
    -l|--list|"")
        list_themes
        exit 0
        ;;
esac

name="${1%.conf}"
file="$themes_dir/$name.conf"
if [ ! -f "$file" ]; then
    echo "theme-switcher: unknown theme '$name'" >&2
    list_themes >&2 || true
    exit 2
fi

mkdir -p "$config_dir"
tmp="$(mktemp "$config_dir/.theme.conf.XXXXXX")"
cat > "$tmp" <<EOF
# Ultimate MangoWM Rice - active compositor theme: $name
# Managed by ~/.local/bin/theme-switcher.
source_optional=$file
EOF
chmod 644 "$tmp"
if [ -e "$target" ] && [ ! -L "$target" ]; then
    backup="$target.bak.$(date +%Y%m%d_%H%M%S)"
    cp -p "$target" "$backup"
fi
mv -f "$tmp" "$target"

echo "Applied Mango theme: $name"
echo "Mango will reload automatically (auto_reload_config=1)."
