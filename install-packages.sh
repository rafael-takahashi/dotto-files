#!/usr/bin/env bash
# Package manifest + installer for these dotfiles (Arch Linux).
# Run on a new machine BEFORE `chezmoi apply`:  ./install-packages.sh
set -euo pipefail

PACMAN=(
    # Core / tooling
    base-devel git chezmoi

    # Hyprland session
    hyprland xdg-desktop-portal-hyprland hyprsunset hyprshot
    mako rofi dolphin ghostty
    network-manager-applet networkmanager upower

    # Audio / media / brightness
    wireplumber pavucontrol playerctl brightnessctl mpv
    mpd rmpc cava

    # Screenshots, recording, clipboard
    grim slurp wf-recorder wl-clipboard libnotify

    # Japanese input
    fcitx5 fcitx5-gtk fcitx5-qt fcitx5-mozc fcitx5-configtool

    # Fonts, theme, OCR data
    ttf-jetbrains-mono-nerd noto-fonts-cjk
    breeze breeze-gtk
    tesseract-data-jpn
)

AUR=(
    waybar-git
    mpvpaper
    rose-pine-hyprcursor
)

# Not packaged: install manually (used by hyprland.lua): okra, sotoo -> ~/.local/bin

sudo pacman -S --needed "${PACMAN[@]}"

if ! command -v yay >/dev/null; then
    tmp=$(mktemp -d)
    git clone https://aur.archlinux.org/yay-bin.git "$tmp/yay-bin"
    (cd "$tmp/yay-bin" && makepkg -si)
    rm -rf "$tmp"
fi

yay -S --needed "${AUR[@]}"

# Music: mpd runs as a user service, playing ~/Music (client: rmpc)
mkdir -p ~/.local/state/mpd/playlists
systemctl --user enable --now mpd
