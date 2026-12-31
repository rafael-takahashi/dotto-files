#!/usr/bin/env bash
# Visualizer window: cava on top, scrolling now-playing title (any MPRIS player) at the bottom.
# Press q in the title pane to close.

if [ "$1" != "--info" ]; then
    # Always start fresh: drop any leftover session from an earlier run.
    tmux -L viz kill-session -t viz 2>/dev/null
    # Own tmux server (-L viz). The title pane is kept at 1 row, since tmux
    # otherwise rescales panes proportionally whenever the window is resized.
    exec tmux -L viz -f /dev/null new-session -s viz cava \; \
        set status off \; \
        set destroy-unattached on \; \
        set-hook client-resized 'resize-pane -t viz:0.1 -y 1' \; \
        set-hook client-attached 'resize-pane -t viz:0.1 -y 1' \; \
        set -g default-terminal tmux-256color \; \
        set -ga terminal-features ',*:RGB' \; \
        set pane-border-style 'fg=#7aa2f7' \; \
        split-window -v -l 1 "$0 --info"
fi

tput civis
printf '\e[?7l'   # no line wrapping
trap 'tput cnorm; tmux -L viz kill-session -t viz 2>/dev/null' EXIT

offset=0
last=""
while true; do
    width=$(($(tput cols) - 2))
    IFS='|' read -r status artist title < <(
        playerctl metadata --format '{{status}}|{{artist}}|{{title}}' 2>/dev/null
    )

    if [ -z "$status" ]; then
        text="Nothing playing"
    else
        text="${artist:+$artist - }$title"
    fi
    [ "$text" != "$last" ] && offset=0 && last="$text"

    # Treadmill: the title repeats on an endless belt moving left.
    loop="$text   ·   "
    belt="$loop"
    while [ "${#belt}" -lt $((width + ${#loop})) ]; do belt+="$loop"; done
    view="${belt:$offset:$width}"
    offset=$(((offset + 1) % ${#loop}))

    printf '\e[H %s\e[J' "$view"

    read -rsn1 -t 0.15 key || true
    [ "$key" = q ] && exit 0
done
