#!/usr/bin/env bash

WALLPAPER_DIR="/home/rafael/Pictures/Wallpapers"
CACHE_FILE="/tmp/wallpaper_map"

refresh_cache() {
    > "$CACHE_FILE"
    find "$WALLPAPER_DIR" -maxdepth 1 -type f | sort | while read -r FILE; do
        NAME=$(basename "$FILE")
        NAME="${NAME%.*}"
        echo "$NAME:$FILE" >> "$CACHE_FILE"
    done
}

STATE_FILE="$HOME/.local/state/wallpaper"

# Works for images, GIFs and videos alike.
apply_wallpaper() {
    pkill -x mpvpaper
    setsid mpvpaper -o "no-audio loop panscan=1.0 image-display-duration=inf hwdec=auto-safe" '*' "$1" >/dev/null 2>&1 &
    mkdir -p "$(dirname "$STATE_FILE")"
    echo "$1" > "$STATE_FILE"
}

# Autostart: restore the last wallpaper (default Arch.jpg).
if [[ "$1" == "--restore" ]]; then
    apply_wallpaper "$(cat "$STATE_FILE" 2>/dev/null || echo "$WALLPAPER_DIR/Arch.jpg")"
    exit 0
fi

if [ ! -s "$CACHE_FILE" ]; then
    refresh_cache
fi

declare -A FILE_MAP
NAMES=()
while IFS=: read -r NAME FILE; do
    NAMES+=("$NAME")
    FILE_MAP["$NAME"]="$FILE"
done < "$CACHE_FILE"

SELECTED=$(printf "%s\n" "${NAMES[@]}" | \
    rofi -dmenu -i -p "Select Wallpaper" -theme-str '
        window {width: 35%; height: 40%;}
    ')

if [ -n "$SELECTED" ]; then
    FILE="${FILE_MAP[$SELECTED]}"
    if [ -n "$FILE" ]; then
        apply_wallpaper "$FILE"
    fi
fi

if [[ "$1" == "--refresh" ]]; then
    refresh_cache
fi
