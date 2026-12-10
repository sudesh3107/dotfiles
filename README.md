# FurrOS i3 rice

A minimal, wallpaper-driven i3 desktop: a 26 px bar, JetBrainsMono Nerd Font,
no separators, warm autumn colors, and a palette that is regenerated from
whatever wallpaper you are using.

The UI palette comes from [matugen](https://github.com/InioX/matugen)
(Material You colors); terminal ANSI colors come from
[wallust](https://codeberg.org/explosion-mental/wallust).

![FurrOS i3 desktop](screenshots/desktop.jpg)

![rofi launcher](screenshots/rofi.jpg)

## Features

- **i3** with 6 px gaps, 2 px borders, and wallpaper-derived window colors.
- **26 px i3bar** using i3status-rs, `JetBrainsMono Nerd Font Medium 11`, no separators.
- **One palette for everything**: i3 bar/borders, i3status-rs, kitty, alacritty,
  dunst, rofi, GTK 3/4, and the i3lock background.
- **Automatic re-theme**: a systemd user path unit watches the wallpaper and
  regenerates the palette when it changes.
- **picom** with dual-kawase blur, rounded corners, and a square/opaque dock rule.
- **Small helpers**: `furros-theme` (apply palette), `furros-lock` (themed lock
  screen), `rice-keys` (Super+F1 cheatsheet).
- **FurrOS-aware**: on FurrOS the helpers delegate to `furros-wallpaper` and
  `furros-picom`, so live wallpapers and the software-GL fallback still work.

## Tested on

Arch Linux / FurrOS 1.0, X11, i3 4.25.1, i3status-rs 0.40.1, picom 13,
alacritty 0.17.0, kitty 0.51.1, dunst 1.13.2, rofi 2.1.2.

## Install

### 1. Packages

Official Arch repositories:

```bash
sudo pacman -S --needed \
  i3-wm i3status-rust picom alacritty kitty dunst rofi \
  feh maim xclip i3lock polkit-gnome network-manager-applet thunar \
  playerctl brightnessctl xdg-user-dirs \
  ttf-nunito ttf-jetbrains-mono-nerd ttf-nerd-fonts-symbols \
  papirus-icon-theme adw-gtk-theme adwaita-cursors noto-fonts matugen
```

`wallust` is in the AUR:

```bash
yay -S wallust
```

You also need a working X session, NetworkManager (for `nm-applet`), PipeWire +
WirePlumber (for the media keys), and the `i3status-rs` binary in `PATH`.

### 2. Dotfiles

```bash
git clone https://github.com/sudesh3107/dotfiles.git
cd dotfiles
./install.sh
```

`install.sh` copies the configs into `~/.config`, the helpers into
`~/.local/bin`, backs up anything it replaces as `*.bak-YYYYMMDD-HHMMSS`, copies
the wallpaper, generates the first palette, and enables the wallpaper watcher.
Run `./install.sh --packages` to install the Arch packages in one go (it will
use `yay`/`paru` for wallust when available).

The files are copied rather than symlinked on purpose: matugen and wallust
rewrite their outputs, and symlinked generated files would dirty this repo.

Log out and back in, or restart i3 with `Super+Shift+R`. The installer keeps an
existing `~/.config/furros/wallpaper.jpg` and `wallpaper.conf` intact.

## Theming

```bash
furros-theme                   # re-theme from the current wallpaper
furros-theme ~/Pictures/tea.jpg # preview a palette without changing the wallpaper
```

Change the wallpaper by pointing `WALLPAPER=` in
`~/.config/furros/wallpaper.conf` at an image and running `rice-wallpaper` (or
just replace `~/.config/furros/wallpaper.jpg`). The systemd path unit notices
the change and runs `furros-theme` automatically.

The pipeline:

```
wallpaper ──> matugen ──> UI templates ──> i3 bar/borders, i3status-rs,
                                         kitty UI, alacritty UI, dunst,
                                         rofi, GTK 3/4, i3lock color
          └─> wallust ──> ANSI templates ──> kitty + alacritty palettes
```

Generated files are overwritten on every run. Edit the templates instead:

| What | Where |
| --- | --- |
| UI palette / matugen settings | `~/.config/matugen/` |
| Terminal ANSI palette / wallust settings | `~/.config/wallust/` |
| Bar height, font, colors | `~/.config/matugen/templates/i3-bar.conf` |
| Window border colors | `~/.config/matugen/templates/i3-client.conf` |
| i3 keybinds | `~/.config/i3/config` |
| Bar blocks | `~/.config/i3status-rust/config.toml` |
| picom effects | `~/.config/picom.conf` |

Disable automatic re-theming with:

```bash
systemctl --user disable --now furros-theme.path
```

More detail: [`config/furros/theming.md`](config/furros/theming.md).

## Keybinds

| Key | Action |
| --- | --- |
| `Super+Return` | terminal (alacritty) |
| `Super+D`, `Super+Space` | rofi launcher |
| `Super+E` | Thunar |
| `Super+Q` | close window |
| `Super+F` | fullscreen |
| `Super+V` | toggle floating |
| `Super+L` | lock screen |
| `Super+F1` | keybind cheatsheet |
| `Super+Shift+C` / `Super+Shift+R` | reload / restart i3 |
| `Super+Shift+E` | exit i3 |
| `Super+Arrows` / `Super+Shift+Arrows` | focus / move window |
| `Super+B` / `Super+N` | split horizontal / vertical |
| `Super+W` / `Super+S` | tabbed / toggle split layout |
| `Super+R` | resize mode |
| `Super+1..9` / `Super+Shift+1..9` | workspace / move to workspace |
| `Print` / `Shift+Print` | selection to clipboard / full screen to `~/Pictures` |
| `XF86Audio*`, `XF86MonBrightness*` | volume, media, brightness |

The same list is installed as `~/.config/furros/keybinds.txt` and shown by
`Super+F1`.

## Layout

```
config/
  i3/                 i3 config + generated bar/border colors
  i3status-rust/      minimal bar blocks + generated theme
  kitty/ alacritty/   terminal configs + generated UI/ANSI palettes
  dunst/ rofi/        notification and launcher configs
  gtk-3.0/ gtk-4.0/   GTK settings + generated CSS colors
  picom/picom.conf    compositor config (installed as ~/.config/picom.conf)
  matugen/            matugen config and UI templates
  wallust/            wallust config and ANSI templates
  systemd/user/       furros-theme.service + .path
  furros/             theming notes, keybinds, wallpaper example
local/bin/            furros-theme, furros-lock, rice-* helpers
wallpapers/           compressed wallpaper preview
screenshots/          README screenshots
install.sh            installer
```

## Notes

- This is the user-level rice from a FurrOS 1.0 install. Distro-level pieces
  (touchpad Xorg rule, fan curve / `coolercontrold`, first-run setup, live
  wallpaper player) are not part of this repo.
- The picom config is based on Bread's config, with the dock opacity/square rule.
- `rice-wallpaper` and `rice-picom` check for FurrOS and defer to the distro
  scripts when they exist, so the same repo works on both FurrOS and plain Arch.
- `show-icons`, `Nunito`, and Papirus/adw-gtk3 are expected for the full look;
  without them the configs still work but fall back to system defaults.

## Wallpaper credit

The bundled `wallpapers/furros-autumn.jpg` is a compressed 1920x1080 preview of
a wallpaper downloaded from the web ("fog autumn" desktop wallpaper). The
original author is unknown; all rights remain with them. It is included only as
a visual preview and is **not** covered by this repository's MIT license.
Replace it with your own image if you prefer.

## License

MIT — see [LICENSE](LICENSE). The wallpaper is excluded.
