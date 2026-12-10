#!/usr/bin/env bash
# FurrOS i3 rice installer.
# Copies the dotfiles into ~/.config and ~/.local/bin, backing up what it replaces.
set -euo pipefail

REPO=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
CONFIG=${XDG_CONFIG_HOME:-$HOME/.config}
BIN=$HOME/.local/bin
STAMP=$(date +%Y%m%d-%H%M%S)
INSTALL_PACKAGES=0

usage() {
    cat <<'EOF'
Usage: ./install.sh [--packages]

  --packages   Install the Arch packages this rice needs (asks for sudo).
               wallust is installed from the AUR when yay/paru is available.

Without --packages, only the dotfiles are installed and missing
dependencies are reported at the end.
EOF
}

for arg in "$@"; do
    case $arg in
    --packages) INSTALL_PACKAGES=1 ;;
    -h | --help)
        usage
        exit 0
        ;;
    *)
        printf 'install.sh: unknown option: %s\n' "$arg" >&2
        usage >&2
        exit 1
        ;;
    esac
done

say() { printf '==> %s\n' "$*"; }
warn() { printf 'warning: %s\n' "$*" >&2; }

PKGS=(
    i3-wm i3status-rust picom alacritty kitty dunst rofi
    feh maim xclip i3lock
    polkit-gnome network-manager-applet thunar
    playerctl brightnessctl xdg-user-dirs
    ttf-nunito ttf-jetbrains-mono-nerd ttf-nerd-fonts-symbols
    papirus-icon-theme adw-gtk-theme adwaita-cursors
    noto-fonts matugen
)

install_packages() {
    command -v pacman >/dev/null 2>&1 || {
        warn "pacman not found; install the packages in README.md manually"
        return 0
    }
    if ((EUID == 0)); then
        pacman -S --needed --noconfirm "${PKGS[@]}"
    elif command -v sudo >/dev/null 2>&1; then
        sudo pacman -S --needed --noconfirm "${PKGS[@]}"
    else
        warn "sudo not found; run this as root: pacman -S --needed ${PKGS[*]}"
        return 0
    fi

    if ! command -v wallust >/dev/null 2>&1 && [[ ! -x $BIN/wallust ]]; then
        if command -v yay >/dev/null 2>&1; then
            yay -S --needed --noconfirm wallust
        elif command -v paru >/dev/null 2>&1; then
            paru -S --needed --noconfirm wallust
        else
            warn "wallust is an AUR package: install it with 'yay -S wallust'"
        fi
    fi
}

backup() {
    local dst=$1
    if [[ -e $dst || -L $dst ]]; then
        cp -a -- "$dst" "$dst.bak-$STAMP"
        printf '    backup: %s -> %s.bak-%s\n' "$dst" "$dst" "$STAMP"
    fi
}

install_file() { # src dst [mode]
    local src=$1 dst=$2 mode=${3:-}
    mkdir -p -- "$(dirname -- "$dst")"
    backup "$dst"
    rm -rf -- "$dst"
    cp -a -- "$src" "$dst"
    [[ -n $mode ]] && chmod "$mode" "$dst"
    return 0
}

install_files() { # src_dir dst_dir
    local src=$1 dst=$2 f
    mkdir -p -- "$dst"
    for f in "$src"/*; do
        [[ -f $f ]] || continue
        install_file "$f" "$dst/$(basename -- "$f")"
    done
}

# ---------------------------------------------------------------- packages
if ((INSTALL_PACKAGES)); then
    say "Installing Arch packages"
    install_packages
fi

# ---------------------------------------------------------------- dotfiles
say "Installing i3, bar, and theme configs"
install_file "$REPO/config/i3/config" "$CONFIG/i3/config"
install_files "$REPO/config/i3/theme" "$CONFIG/i3/theme"

install_file "$REPO/config/i3status-rust/config.toml" "$CONFIG/i3status-rust/config.toml"
install_files "$REPO/config/i3status-rust/themes" "$CONFIG/i3status-rust/themes"

say "Installing terminal, notification, launcher, and GTK configs"
install_files "$REPO/config/kitty" "$CONFIG/kitty"
install_files "$REPO/config/alacritty" "$CONFIG/alacritty"
install_file "$REPO/config/dunst/dunstrc" "$CONFIG/dunst/dunstrc"
install_file "$REPO/config/rofi/config.rasi" "$CONFIG/rofi/config.rasi"
install_files "$REPO/config/gtk-3.0" "$CONFIG/gtk-3.0"
install_files "$REPO/config/gtk-4.0" "$CONFIG/gtk-4.0"
install_file "$REPO/config/picom/picom.conf" "$CONFIG/picom.conf"

say "Installing matugen and wallust templates"
install_file "$REPO/config/matugen/config.toml" "$CONFIG/matugen/config.toml"
install_files "$REPO/config/matugen/templates" "$CONFIG/matugen/templates"
install_file "$REPO/config/wallust/wallust.toml" "$CONFIG/wallust/wallust.toml"
install_files "$REPO/config/wallust/templates" "$CONFIG/wallust/templates"

say "Installing helper scripts"
install_file "$REPO/local/bin/furros-theme" "$BIN/furros-theme" 755
install_file "$REPO/local/bin/furros-lock" "$BIN/furros-lock" 755
install_file "$REPO/local/bin/rice-wallpaper" "$BIN/rice-wallpaper" 755
install_file "$REPO/local/bin/rice-picom" "$BIN/rice-picom" 755
install_file "$REPO/local/bin/rice-keys" "$BIN/rice-keys" 755

say "Installing docs, keybinds, wallpaper, and systemd units"
install_file "$REPO/config/furros/theming.md" "$CONFIG/furros/theming.md"
install_file "$REPO/config/furros/keybinds.txt" "$CONFIG/furros/keybinds.txt"
install_file "$REPO/config/systemd/user/furros-theme.service" "$CONFIG/systemd/user/furros-theme.service"
install_file "$REPO/config/systemd/user/furros-theme.path" "$CONFIG/systemd/user/furros-theme.path"

if [[ -f $CONFIG/furros/wallpaper.jpg ]]; then
    say "Keeping the existing wallpaper at $CONFIG/furros/wallpaper.jpg"
else
    install_file "$REPO/wallpapers/furros-autumn.jpg" "$CONFIG/furros/wallpaper.jpg"
fi
if [[ -f $CONFIG/furros/wallpaper.conf ]]; then
    say "Keeping the existing $CONFIG/furros/wallpaper.conf"
else
    install_file "$REPO/config/furros/wallpaper.conf.example" "$CONFIG/furros/wallpaper.conf"
fi

# ---------------------------------------------------------------- theme
say "Generating the palette from the wallpaper"
if command -v matugen >/dev/null 2>&1 || [[ -x $BIN/matugen ]]; then
    if command -v wallust >/dev/null 2>&1 || [[ -x $BIN/wallust ]]; then
        "$BIN/furros-theme" || warn "theme generation failed; run furros-theme after fixing the errors above"
    else
        warn "wallust not found; install it, then run: $BIN/furros-theme"
    fi
else
    warn "matugen not found; install it, then run: $BIN/furros-theme"
fi

# ---------------------------------------------------------------- services
if command -v systemctl >/dev/null 2>&1; then
    systemctl --user daemon-reload 2>/dev/null || true
    if systemctl --user enable --now furros-theme.path 2>/dev/null; then
        say "Enabled the wallpaper watcher (furros-theme.path)"
    else
        warn "could not enable furros-theme.path (no user systemd session?)"
    fi
fi

# ---------------------------------------------------------------- checks
say "Checking dependencies"
missing=()
for cmd in i3 i3status-rs picom alacritty kitty dunst rofi feh maim xclip i3lock playerctl brightnessctl thunar; do
    command -v "$cmd" >/dev/null 2>&1 || missing+=("$cmd")
done
command -v matugen >/dev/null 2>&1 || [[ -x $BIN/matugen ]] || missing+=("matugen")
command -v wallust >/dev/null 2>&1 || [[ -x $BIN/wallust ]] || missing+=("wallust (AUR)")

if ((${#missing[@]})); then
    warn "missing commands: ${missing[*]}"
else
    say "All runtime commands found"
fi

if command -v fc-list >/dev/null 2>&1; then
    fc-list | grep -qi 'JetBrainsMono Nerd Font' || warn "JetBrainsMono Nerd Font is missing (ttf-jetbrains-mono-nerd)"
    fc-list | grep -qi 'Nunito' || warn "Nunito is missing (ttf-nunito)"
fi

cat <<EOF

Installed to $CONFIG and $BIN.

Next steps:
  1. Log out and back in, or restart i3 with Super+Shift+R.
  2. Press Super+F1 for the keybind cheatsheet.
  3. Change the wallpaper in $CONFIG/furros/wallpaper.conf,
     then run: $BIN/furros-theme
  4. Add $BIN to PATH if 'furros-theme' is not found in a terminal.
EOF
