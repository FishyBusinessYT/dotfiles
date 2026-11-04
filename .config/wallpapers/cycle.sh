#!/bin/zsh

INTERVAL=5m
WALLPAPERS_DIR="$HOME/.config/wallpapers"

# Wait for daemon
until awww query >/dev/null 2>&1; do sleep 0.2; done

awww img "$WALLPAPERS_DIR/current.png" --transition-step=255

while true; do
    sleep $INTERVAL

    # Select random wallpaper
    WALLPAPER=$(find "$WALLPAPERS_DIR" \
        -type f -iname "*.png" \
        -not -iname "current.png" \
        | shuf -n 1
    )

    # Set it
    cp $WALLPAPER $WALLPAPERS_DIR/current.png
    awww img "$WALLPAPERS_DIR/current.png" \
        -t center \
        --transition-step 255 \
        --transition-fps 60

    # Reload hyprlock IF it's running and has been for over 1 second
    pid=$(pidof -s hyprlock)
    if [ -n "$pid" ]; then
        if [ "$(ps -o etimes= -p "$pid" | tr -d " ")" -lt 1 ]; then
            sleep 1;
        fi
        kill -USR2 "$pid"
    fi
done
