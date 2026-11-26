# Ultimate MangoWM Rice

A clean, organized rice for [MangoWM](https://github.com/mangowm/mango) (MangoWC),
the dwl-inspired Wayland compositor. Catppuccin Mocha colours, a native Mango
Waybar layout, tag-based tiling, and a full set of keyboard/mouse bindings.

## Features

- MangoWM 0.18+ config split into `config.conf`, `env.conf`, `theme.conf`,
  `input.conf`, `layout.conf`, `rules.conf`, `bind.conf`, `autostart.conf`
- Waybar with Mango IPC modules (`mango/workspaces`, `mango/layout`,
  `mango/window`) and a Catppuccin Mocha pill style
- Fuzzel launcher, Mako notifications, swaylock, optional wlogout menu
- Three compositor themes with a switching script
- 8 tags with per-tag layouts (tile, center tile, dwindle, grid, monocle, ...)
- Wallpaper management with waypaper's thumbnail picker (plus a CLI fallback)
- Working file dialogs for Flatpak apps via xdg-desktop-portal
- Backup-safe installation; user overrides are not symlinked into the repo

## Requirements

| Package | Purpose |
| --- | --- |
| `mangowm` (0.18+) | compositor; `mango -p` validates the config |
| `mmsg` (ships with Mango) | action-menu reload/quit and idle monitor sleep |
| `waybar` built with Mango IPC modules | status bar (`mango/workspaces`, `mango/layout`, `mango/window`) |
| `fuzzel` | application launcher / dmenu for the action menu |
| `mako` | notifications |
| `swaybg` and `waypaper` | wallpaper backend and thumbnail picker |
| `swaylock`, `wlogout` | screen lock and logout menu (optional) |
| `xdg-desktop-portal`, `xdg-desktop-portal-gtk`, `xdg-desktop-portal-wlr` | file dialogs and screen sharing |
| `ghostty`, `alacritty`, `ski`, `code`, `com.microsoft.Edge` | default apps (change the `var=` lines in `config.conf`) |
| `wpctl`, `playerctl`, `brightnessctl` | media keys |
| `grim`, `slurp`, `satty`, `flameshot`, `wl-clipboard` | screenshots |
| `cliphist`, `wl-clip-persist` | clipboard history (optional) |
| `fzf`, `kitty` | terminal wallpaper picker with image previews (optional) |

If your Waybar has no `mango/*` modules, use
[mangobar](https://github.com/mangowm/mangobar) or a newer Waybar build; the
old `ext/workspaces` module is labwc/sway-specific and is not used here.

## Installation

```bash
git clone <repo-url> ~/.config/mango-rice
cd ~/.config/mango-rice
./install.sh            # or: make install
```

The installer backs up existing configs to `~/.config.bak.<timestamp>/`, links
the Mango files individually, copies the compositor themes, and removes a stale
`~/.config/labwc` symlink if it pointed into this checkout.

Validate and start the compositor:

```bash
mango -p                # check ~/.config/mango/config.conf
mango                   # from a TTY, or pick Mango in your display manager
```

Config changes hot-reload because `auto_reload_config=1` is enabled. You can
also force a reload with `Super+Shift+r`.

## Directory structure

```text
.
├── configs/
│   ├── mango/          # MangoWM compositor config
│   │   ├── config.conf     # variables + source list
│   │   ├── env.conf        # env=NAME,value entries
│   │   ├── theme.conf      # active compositor theme (generated or linked)
│   │   ├── themes/         # catppuccin-mocha, nord, gruvbox-dark
│   │   ├── input.conf      # keyboard, touchpad, cursor
│   │   ├── layout.conf     # tags, layouts, gaps
│   │   ├── rules.conf      # window/layer/monitor rules
│   │   ├── bind.conf       # keys and mouse bindings
│   │   ├── autostart.conf  # exec_once hook
│   │   ├── autostart.sh    # guarded startup script
│   │   └── autostart.d/    # optional user hooks
│   ├── waybar/         # Waybar config and Catppuccin style
│   ├── fuzzel/         # launcher
│   ├── mako/           # notifications
│   ├── swaylock/       # screen locker
│   ├── waypaper/       # GUI wallpaper picker template
│   ├── wlogout/        # logout menu (optional)
│   ├── rofi/           # empty placeholder
│   └── xdg-desktop-portal/
│       └── mango-portals.conf
├── scripts/            # menu, screenshot, wallpaper and theme utilities
├── themes/             # GTK, icon and cursor themes
├── wallpapers/         # wallpaper collection
├── fonts/              # local fonts
├── assets/             # other assets
├── install.sh
├── Makefile
└── README.md
```

## Keybindings

Super is the main modifier. The full list is in `configs/mango/bind.conf`.

| Binding | Action |
| --- | --- |
| `Super+Space` | Fuzzel launcher |
| `Super+Return` / `Super+Shift+Return` | Ghostty / Alacritty |
| `Super+e` / `Super+w` | File manager / browser |
| `Super+Escape` | Action menu (terminal, settings, lock, reload, quit, ...) |
| `Super+Shift+w` | waypaper thumbnail picker |
| `Super+q` / `Super+Ctrl+Shift+q` | Close / force-close window |
| `Super+m` / `Super+Shift+m` | Minimise / restore |
| `Super+f` / `Super+Shift+f` | Maximise / fullscreen |
| `Super+v` / `Super+Shift+v` | Floating / fake-fullscreen |
| `Super+g` | Toggle gaps |
| `Super+d` | Show desktop (switch to an adjacent empty tag) |
| `Super+Tab` / `Super+Shift+Tab` | Next / previous window |
| `Super+arrows` | Focus window in direction |
| `Super+Shift+arrows` | Move window in direction |
| `Super+Ctrl+Shift+arrows` | Resize focused window |
| `Super+Ctrl+arrows` | Master area size / master count |
| `Super+z` | Swap focused window with master |
| `Super+t` / `Super+Shift+t` | Cycle layout / reset to tile |
| `Super+y` | Monocle layout |
| Numpad `1`–`9` | Directly select a layout |
| `Super+1`–`Super+8` | View tag |
| `Super+Shift+1`–`8` | Move window to tag silently |
| `Super+Ctrl+1`–`8` | Move window to tag and follow |
| `Super+0` | View all tags |
| `Super+l` | Lock screen |
| `Super+Shift+r` | Reload Mango config |
| `Super+Shift+q` | wlogout menu |
| `Super+Ctrl+Alt+BackSpace` | Quit Mango |
| `Print` / `Super+Print` / `Super+Shift+Print` | flameshot / annotated region / region to clipboard |
| Media keys | Volume, mute, mic mute, playback, brightness |
| `Super+left/right drag` | Move / resize window |

### Tags and layouts

Mango uses tags, not numbered workspaces; each tag keeps its own layout. This
rice uses 8 tags, matching the old desktop count. Tag 8 is monocle, tags 1–4
are master-stack tile, 5 is center tile, 6 is dwindle, and 7 is grid. Edit
`configs/mango/layout.conf` to change them.

## Wallpaper

waypaper shows images as a clickable thumbnail grid:

```bash
waypaper              # also Super+Shift+w
waypaper --random
waypaper --restore
```

`wallpaper-switcher` is the CLI fallback (waypaper when available, otherwise
fzf with kitty previews or fuzzel):

```bash
~/.local/bin/wallpaper-switcher --list
~/.local/bin/wallpaper-switcher --current
```

Extra search directories go in `~/.config/mango/wallpaper-dirs`. Scaling mode
can be set with `MW_WALLPAPER_MODE=fit` (or the legacy
`LW_WALLPAPER_MODE=fit`).

## Themes

The compositor theme is a separate sourced file so it can be changed without
editing the main config:

```bash
~/.local/bin/theme-switcher              # list themes
~/.local/bin/theme-switcher nord         # apply a theme
```

Available: `catppuccin-mocha` (default), `nord`, `gruvbox-dark`. The selected
theme is kept in `~/.config/mango/theme.conf`; the installer restores it on
reinstall. GTK/Qt application colours are still controlled by the top-level
`themes/` directory.

## File dialogs in Flatpak apps

The `wlr` portal backend only implements ScreenCast and Screenshot. If it is
the wildcard fallback, other interfaces can resolve to a GNOME backend that
cannot start outside GNOME, and Flatpak open/save dialogs fail silently.

The installer links a user-level override to
`~/.config/xdg-desktop-portal/mango-portals.conf`, which prefers `gtk` for
FileChooser/Settings and keeps `wlr` for ScreenCast/Screenshot. After editing
it:

```bash
systemctl --user restart xdg-desktop-portal
```

## Migrating from the old labwc rice

- `configs/labwc/` is gone; the compositor config is now `configs/mango/`.
- The XML menu is replaced by `scripts/menu.sh` on `Super+Escape` and
  `Super+middle-click`.
- Snap regions are replaced by Mango layouts and master-area bindings; use the
  numpad layout keys or `Super+t`.
- Show Desktop is replaced by `Super+d`, which switches to an adjacent empty
  tag (`view_insert,next`).
- `labwc-portals.conf` became `mango-portals.conf`.
- Wallpaper state moved from `~/.local/state/labwc/` to
  `~/.local/state/mango/`.
- The installer only removes a `~/.config/labwc` symlink if it pointed into
  this checkout; other labwc configurations are left untouched.

## Backup

The installer creates timestamped backups of existing configurations in
`~/.config.bak.<timestamp>/`. `make backup` creates one without installing.

## License

See [LICENSE](LICENSE).
