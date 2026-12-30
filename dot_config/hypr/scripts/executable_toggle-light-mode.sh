#!/usr/bin/env bash
# Toggle dark/light theme for waybar, rofi, ghostty and GTK apps.

STATE_FILE="$HOME/.local/state/theme-mode"
CURRENT=$(cat "$STATE_FILE" 2>/dev/null || echo dark)
[ "$CURRENT" = dark ] && NEW=light || NEW=dark

# Palettes: copy the chosen one into place.
cp ~/.config/waybar/colors-$NEW.css ~/.config/waybar/colors.css
cp ~/.config/rofi/colors-$NEW.rasi ~/.config/rofi/colors.rasi
cp ~/.config/ghostty/colors-$NEW.ghostty ~/.config/ghostty/colors.ghostty

# GTK apps and browsers.
if [ "$NEW" = light ]; then
    SCHEME=prefer-light; DARK=false
else
    SCHEME=prefer-dark; DARK=true
fi
gsettings set org.gnome.desktop.interface color-scheme "$SCHEME"
for ini in ~/.config/gtk-3.0/settings.ini ~/.config/gtk-4.0/settings.ini; do
    [ -f "$ini" ] && sed -i "s/^gtk-application-prefer-dark-theme=.*/gtk-application-prefer-dark-theme=$DARK/" "$ini"
done

mkdir -p "$(dirname "$STATE_FILE")"
echo "$NEW" > "$STATE_FILE"

pkill -SIGUSR2 waybar
