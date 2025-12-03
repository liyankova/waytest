#!/bin/bash
# Path: ~/.config/waybridge/scripts/random_wallpaper.sh
# Description: Pick a random wallpaper and apply theme

WALL_DIR="$HOME/Pictures/wallpapers"
SCRIPTS_DIR="$HOME/.config/waybridge/scripts"

# Get random file
RANDOM_WALL=$(find "$WALL_DIR" -type f \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.webp" \) | shuf -n 1)

if [ -z "$RANDOM_WALL" ]; then
    notify-send "Error" "No wallpapers found in $WALL_DIR"
    exit 1
fi

# Apply using master switcher
# Defaulting to scheme-fruit-salad for random surprises, 
"$SCRIPTS_DIR/theme_switcher.sh" matugen "$RANDOM_WALL" scheme-fruit-salad
# Notify
NAME=$(basename "$RANDOM_WALL")
notify-send "Random Wallpaper" "Applying: $NAME" -i "$RANDOM_WALL"

