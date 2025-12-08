#!/bin/bash

WALLPAPER_PATH="$1"

if [ -z "$WALLPAPER_PATH" ] || [ ! -f "$WALLPAPER_PATH" ]; then
    echo "Error: Invalid wallpaper path"
    exit 1
fi

# 1. Apply Wallpaper (Swww)
swww img "$WALLPAPER_PATH" --transition-type grow --transition-pos 0.854,0.977 --transition-step 90

# 2. Generate Colors (Matugen)
# This will overwrite files in ~/.config/waybridge/... based on your config.toml
matugen image "$WALLPAPER_PATH"

ln -sf "$WALLPAPER_PATH" "$HOME/.cache/current_wallpaper.png"

if systemctl --user is-active --quiet waybar.service; then
    echo ":: Restarting Waybar Service..."
    systemctl --user reload-or-restart waybar.service
else
    killall waybar
    # sleep briefly to ensure port release
    sleep 0.5 
    uwsm app -- waybar &
fi

# 3. Notification
hyprctl notify 1 2000 0 "Rice Updated!"
