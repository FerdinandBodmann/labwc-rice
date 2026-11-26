#!/usr/bin/env bash
set -euo pipefail

# Ultimate MangoWM Rice Installer
# Backs up existing configs and sets up symlinks

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TIMESTAMP="$(date +%Y%m%d_%H%M%S)"
BACKUP_DIR="${HOME}/.config.bak.${TIMESTAMP}"

echo "=== Ultimate MangoWM Rice Installer ==="
echo "Installing from: ${SCRIPT_DIR}"
echo "Backup directory: ${BACKUP_DIR}"
echo ""

mkdir -p "${HOME}/.config"
mkdir -p "${HOME}/.local/bin"

# Remember a selected compositor theme before touching ~/.config/mango.
# Both the old symlink form and the new `source_optional=` form are supported.
saved_theme=""
theme_conf="${HOME}/.config/mango/theme.conf"
if [ -L "${theme_conf}" ]; then
    saved_theme="$(basename "$(readlink -f "${theme_conf}" 2>/dev/null || true)" .conf)"
elif [ -f "${theme_conf}" ]; then
    saved_theme="$(sed -n 's/^source_optional=.*\/themes\/\([^/]*\)\.conf$/\1/p' "${theme_conf}" | head -n 1)"
fi

# Back up existing configs if they are real directories (never follow links).
configs_to_backup=("mango" "waybar" "rofi" "fuzzel" "swaylock" "wlogout" "mako")
for cfg in "${configs_to_backup[@]}"; do
    if [ -e "${HOME}/.config/${cfg}" ] && [ ! -L "${HOME}/.config/${cfg}" ]; then
        mkdir -p "${BACKUP_DIR}"
        mv "${HOME}/.config/${cfg}" "${BACKUP_DIR}/${cfg}" 2>/dev/null || true
        echo "Backed up existing ~/.config/${cfg}"
    fi
done

# An older version of this rice linked the whole directory. Replace that link
# with a real directory so individual files (including themes) can be managed.
if [ -L "${HOME}/.config/mango" ]; then
    rm -f "${HOME}/.config/mango"
    echo "Removed old ~/.config/mango symlink"
fi
mkdir -p "${HOME}/.config/mango"

# Clean up a stale labwc symlink left by a previous installation of this repo.
if [ -L "${HOME}/.config/labwc" ]; then
    target="$(readlink -f "${HOME}/.config/labwc" 2>/dev/null || true)"
    case "${target}" in
        "${SCRIPT_DIR}/configs/"*)
            rm -f "${HOME}/.config/labwc"
            echo "Removed stale ~/.config/labwc symlink"
            ;;
    esac
fi

link_file() {
    local src="$1" dst="$2"
    ln -sfn "${src}" "${dst}"
    echo "Linked ${dst} -> ${src}"
}

# Mango configuration files.
for file in config.conf env.conf input.conf layout.conf rules.conf bind.conf autostart.conf autostart.sh; do
    link_file "${SCRIPT_DIR}/configs/mango/${file}" "${HOME}/.config/mango/${file}"
done

# User hook directory.
ln -sfn "${SCRIPT_DIR}/configs/mango/autostart.d" "${HOME}/.config/mango/autostart.d"
echo "Linked ~/.config/mango/autostart.d"

# Compositor themes are copied so theme-switcher can rewrite theme.conf
# without writing into the rice checkout.
mkdir -p "${HOME}/.config/mango/themes"
cp -f "${SCRIPT_DIR}"/configs/mango/themes/*.conf "${HOME}/.config/mango/themes/"
echo "Installed Mango themes to ~/.config/mango/themes"

if [ -n "${saved_theme}" ] && [ -f "${HOME}/.config/mango/themes/${saved_theme}.conf" ]; then
    cat > "${HOME}/.config/mango/theme.conf" <<EOF
# Ultimate MangoWM Rice - active compositor theme: ${saved_theme}
# Restored by install.sh; managed by ~/.local/bin/theme-switcher.
source_optional=${HOME}/.config/mango/themes/${saved_theme}.conf
EOF
    echo "Restored theme: ${saved_theme}"
else
    link_file "${SCRIPT_DIR}/configs/mango/theme.conf" "${HOME}/.config/mango/theme.conf"
fi

# Companion application configs.
for cfg in waybar rofi fuzzel swaylock wlogout mako; do
    if [ -e "${SCRIPT_DIR}/configs/${cfg}" ]; then
        ln -sfn "${SCRIPT_DIR}/configs/${cfg}" "${HOME}/.config/${cfg}"
        echo "Linked ~/.config/${cfg} -> ${SCRIPT_DIR}/configs/${cfg}"
    fi
done

# Install scripts to ~/.local/bin.
for script in "${SCRIPT_DIR}/scripts"/*.sh; do
    if [ -f "${script}" ]; then
        script_name="$(basename "${script}" .sh)"
        ln -sfn "${script}" "${HOME}/.local/bin/${script_name}"
        chmod +x "${script}" "${HOME}/.local/bin/${script_name}"
        echo "Installed script: ${script_name}"
    fi
done

# Seed the waypaper config if it is missing. It cannot be symlinked because
# waypaper rewrites the file whenever it saves a setting.
if [ -f "${SCRIPT_DIR}/configs/waypaper/config.ini" ] && [ ! -f "${HOME}/.config/waypaper/config.ini" ]; then
    mkdir -p "${HOME}/.config/waypaper"
    cp "${SCRIPT_DIR}/configs/waypaper/config.ini" "${HOME}/.config/waypaper/config.ini"
    echo "Seeded ~/.config/waypaper/config.ini"
fi

# Portal routing. The wlr backend only implements ScreenCast/Screenshot; without
# this override Flatpak open/save dialogs are sent to a backend that cannot run
# outside its parent desktop. Only this single file is linked.
if [ -f "${SCRIPT_DIR}/configs/xdg-desktop-portal/mango-portals.conf" ]; then
    mkdir -p "${HOME}/.config/xdg-desktop-portal"
    ln -sfn "${SCRIPT_DIR}/configs/xdg-desktop-portal/mango-portals.conf" \
            "${HOME}/.config/xdg-desktop-portal/mango-portals.conf"
    echo "Linked ~/.config/xdg-desktop-portal/mango-portals.conf"
fi

# Copy GTK/icon/cursor themes if present.
if [ -d "${SCRIPT_DIR}/themes" ] && [ -n "$(find "${SCRIPT_DIR}/themes" -mindepth 1 ! -name '.gitkeep' -print -quit)" ]; then
    mkdir -p "${HOME}/.local/share/themes"
    find "${SCRIPT_DIR}/themes" -mindepth 1 ! -name '.gitkeep' -exec cp -r {} "${HOME}/.local/share/themes/" \; 2>/dev/null || true
    echo "Installed themes to ~/.local/share/themes"
fi

# Copy wallpapers if present.
if [ -d "${SCRIPT_DIR}/wallpapers" ] && [ -n "$(find "${SCRIPT_DIR}/wallpapers" -mindepth 1 ! -name '.gitkeep' -print -quit)" ]; then
    mkdir -p "${HOME}/Pictures/wallpapers"
    find "${SCRIPT_DIR}/wallpapers" -mindepth 1 ! -name '.gitkeep' -exec cp -r {} "${HOME}/Pictures/wallpapers/" \; 2>/dev/null || true
    echo "Installed wallpapers to ~/Pictures/wallpapers"
fi

# Copy fonts if present.
if [ -d "${SCRIPT_DIR}/fonts" ] && [ -n "$(find "${SCRIPT_DIR}/fonts" -mindepth 1 ! -name '.gitkeep' -print -quit)" ]; then
    mkdir -p "${HOME}/.local/share/fonts"
    find "${SCRIPT_DIR}/fonts" -mindepth 1 ! -name '.gitkeep' -exec cp -r {} "${HOME}/.local/share/fonts/" \; 2>/dev/null || true
    fc-cache -f -v >/dev/null 2>&1 || true
    echo "Installed fonts to ~/.local/share/fonts"
fi

echo ""
echo "Installation complete!"
echo "Backups saved to: ${BACKUP_DIR}"
echo "Start Mango with: mango   (validate first: mango -p)"
