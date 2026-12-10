# Dynamic theming

The whole desktop palette is generated from the active wallpaper: i3 bar and
borders, i3status-rs, kitty, alacritty, dunst, rofi, GTK 3/4, and the lock
screen color.

## Apply

```bash
furros-theme                 # use the current wallpaper
furros-theme /path/image.png # preview another image (does not change the wallpaper)
```

`furros-theme` needs `matugen` (UI palette) and `wallust` (terminal ANSI
palette). Both are found in `PATH` or in `~/.local/bin`; override with the
`MATUGEN` / `WALLUST` environment variables.

## Automatic re-theme

The systemd user path unit `furros-theme.path` watches the wallpaper files.
Changing the wallpaper by any means that updates one of these triggers a
re-theme:

- `~/.config/furros/wallpaper.conf`
- `~/.config/furros/wallpaper.jpg`
- `~/.config/furros/current.png`
- `/usr/share/backgrounds/furros/current.png` (FurrOS)

## What is themed

| App | Generated file |
| --- | --- |
| i3 bar | `~/.config/i3/theme/bar.conf` |
| i3 window borders | `~/.config/i3/theme/client-colors.conf` |
| i3status-rs | `~/.config/i3status-rust/themes/furros.toml` |
| alacritty | `~/.config/alacritty/theme-{ui,ansi}.toml` |
| kitty | `~/.config/kitty/theme-{ui,ansi}.conf` |
| dunst | `~/.config/dunst/dunstrc` |
| rofi | `~/.config/rofi/config.rasi` |
| GTK 3 / GTK 4 | `~/.config/gtk-3.0/gtk.css`, `~/.config/gtk-4.0/gtk.css` |
| i3lock color | `~/.cache/furros-theme/lock-color` |

## Where to customize

Edit the templates, not the generated files:

- UI palette (matugen): `~/.config/matugen/templates/`
- UI settings: `~/.config/matugen/config.toml`
- Terminal ANSI palette (wallust): `~/.config/wallust/templates/`
- ANSI settings: `~/.config/wallust/wallust.toml`

## Reload behavior

- alacritty reloads changed config files live.
- kitty reloads on `SIGUSR1` (sent automatically).
- dunst reloads with `dunstctl reload` (sent automatically).
- i3 restarts to pick up bar/border colors (automatic when the theme applies).
- New GTK apps pick up the palette on launch; already-open GTK apps need a restart.

## Disable

```bash
systemctl --user disable --now furros-theme.path
```
