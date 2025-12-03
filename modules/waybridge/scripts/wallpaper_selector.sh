#!/bin/bash
# Path: ~/.config/waybridge/scripts/wallpaper_selector.sh
# Description: Select wallpaper with thumbnails using Rofi

# Configs
WALL_DIR="$HOME/Pictures/wallpapers"
ROFI_CONFIG="$HOME/.config/waybridge/rofi/config.rasi"
SCRIPTS_DIR="$HOME/.config/waybridge/scripts"

# Check directory
if [ ! -d "$WALL_DIR" ]; then
    notify-send "Error" "Wallpaper directory not found."
    exit 1
fi

# Generate List for Rofi with Icons
# Format: "Filename\0icon\x1fAbsolutePath"
# We pipe this list directly into rofi
SELECTED=$( find "$WALL_DIR" -type f \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.webp" \) | while read -r img; do
    echo -en "$(basename "$img")\0icon\x1f$img\n"
done | rofi -dmenu \
    -i \
    -show-icons \
    -p "Wallpaper" \
    -conf "$ROFI_CONFIG" \
    -theme-str 'window {width: 800px;} listview {lines: 6; columns: 4; fixed-height: false;} element {orientation: vertical; padding: 10px;} element-icon {size: 120px;} element-text {horizontal-align: 0.5;}' )

# Execution Logic
if [ ! -z "$SELECTED" ]; then
    FULL_PATH="$WALL_DIR/$SELECTED"
    
    # Notify User
    notify-send "Wallpaper" "Applying: $SELECTED" -i "$FULL_PATH"
    
    # Apply using master switcher (Defaulting to fidelity scheme)
    "$SCRIPTS_DIR/theme_switcher.sh" matugen "$FULL_PATH" scheme-fidelity
fi
