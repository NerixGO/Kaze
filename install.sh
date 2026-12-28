#!/usr/bin/env bash
# Kaze installer (Fedora only).
#
#   git clone https://github.com/NerixGO/Kaze.git ~/Kaze-dotfiles
#   ~/Kaze-dotfiles/install.sh
#
# Installs the programs and fonts, then links the configs into ~/.config.
# Configs you already have are moved to a backup folder, never deleted.
# Safe to run again.

set -euo pipefail

KAZE="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}"
FONTS="${XDG_DATA_HOME:-$HOME/.local/share}/fonts"
BACKUP="$HOME/kaze-backup-$(date +%Y%m%d-%H%M%S)"

FOLDERS=(sway waybar kitty fuzzel mako gtklock nvim imv zathura mpv)

PACKAGES=(
    sway swaybg swayidle gtklock                # desktop and lock screen
    waybar fuzzel mako libnotify                # bar, launcher, notifications
    kitty neovim                                # terminal, editor
    Thunar gvfs tumbler                         # files, trash and USB, previews
    imv mpv zathura zathura-pdf-mupdf           # pictures, videos, PDFs
    file-roller thunar-archive-plugin           # zip files
    lxqt-policykit                              # password window
    adw-gtk3-theme papirus-icon-theme           # dark apps
    wtype wl-clipboard cliphist jq              # copy/paste keys, clipboard history
    grim slurp                                  # screenshots
    wireplumber pulseaudio-utils playerctl      # sound and media keys
    brightnessctl NetworkManager-tui            # brightness, Wi-Fi menu
    jetbrains-mono-fonts fontawesome-7-free-fonts
    curl fontconfig
)

say()  { printf '\e[33m==>\e[0m %s\n' "$*"; }
stop() { printf '\e[31mError:\e[0m %s\n' "$*" >&2; exit 1; }
ask()  { local a=""; read -r -p "$1 [y/N] " a || true; [[ "$a" == [yY]* ]]; }

# ---- Checks
[[ $EUID -ne 0 ]] || stop "Run this as your normal user, without sudo."
grep -qE '^ID=("?)fedora|^ID_LIKE=.*fedora' /etc/os-release || stop "Kaze's installer only supports Fedora."
command -v dnf >/dev/null || stop "dnf was not found."

# ---- Programs
say "Installing programs and fonts"
sudo dnf install -y "${PACKAGES[@]}"

# ---- Wi-Fi icons (Fedora's own copy of this font is too old)
if [[ ! -s "$FONTS/MaterialIconsRound-Regular.otf" ]]; then
    say "Downloading the Wi-Fi icon font"
    mkdir -p "$FONTS"
    tmp="$(mktemp)"
    trap 'rm -f "$tmp"' EXIT
    curl -fL --retry 3 -o "$tmp" \
        https://github.com/google/material-design-icons/raw/master/font/MaterialIconsRound-Regular.otf
    install -m 644 "$tmp" "$FONTS/MaterialIconsRound-Regular.otf"
    fc-cache -f "$FONTS"
fi

# ---- Configs
say "Linking configs"
mkdir -p "$CONFIG"
for name in "${FOLDERS[@]}"; do
    target="$CONFIG/$name"
    if [[ "$(readlink -f "$target" || true)" == "$KAZE/$name" ]]; then
        echo "    $name: already linked"
        continue
    fi
    if [[ -e "$target" || -L "$target" ]]; then
        mkdir -p "$BACKUP"
        mv "$target" "$BACKUP/"
        echo "    $name: your old one is in $BACKUP"
    fi
    ln -s "$KAZE/$name" "$target"
    echo "    $name: linked"
done

# ---- Default apps
say "Choosing which app opens which files"
"$KAZE/apps/defaults.sh"

# ---- Colors (written by theme.sh, so they are not in git)
if [[ ! -e "$KAZE/sway/colors.conf" ]]; then
    say "Setting the gold theme"
    "$KAZE/sway/theme.sh" gold
fi

# ---- Power button
if [[ ! -e /etc/systemd/logind.conf.d/kaze.conf ]]; then
    echo
    echo "In Kaze on Sway, the power button locks the screen. Normally it shuts the computer down."
    if ask "Turn off the shutdown, so it only locks? (changes a system setting)"; then
        sudo mkdir -p /etc/systemd/logind.conf.d
        printf '[Login]\nHandlePowerKey=ignore\n' | sudo tee /etc/systemd/logind.conf.d/kaze.conf >/dev/null
        sudo systemctl reload systemd-logind
    fi
fi

# ---- Done
echo
say "Kaze is installed."
cat <<TEXT

  Sway:      log out, then choose Sway on the login screen (or run: sway).
  Hyprland:  not installed or changed by this script. If you use it, only the
             bar, launcher, terminal and other apps are themed. Make Hyprland
             start "waybar" and "mako" when it opens.

  Super (Windows key, or Cmd on a Mac):
    Super+Enter  terminal          Super+Space   apps
    Super+C / V  copy / paste      Super+Escape  lock
    Super+Q      close window      Ctrl+Space    US / RU layout

  To change the keyboard layouts, edit xkb_layout in $CONFIG/sway/config
TEXT
