#!/bin/bash
# Path: ~/.config/waybridge/scripts/style_selector.sh
# Description: Change Matugen scheme type for the CURRENT wallpaper

ROFI_CONFIG="$HOME/.config/waybridge/rofi/config.rasi"
SCRIPTS_DIR="$HOME/.config/waybridge/scripts"

# 1. Get Current Wallpaper
# Using swww query to get the current image path
# Output format: "eDP-1: /path/to/image.jpg, ..."
CURRENT_WALL=$(swww query | awk -F 'image: ' '{print $2}' | awk -F ',' '{print $1}' | head -n 1)

if [ -z "$CURRENT_WALL" ]; then
    notify-send "Error" "No wallpaper detected from swww."
    exit 1
fi

# 2. Define Matugen Types (Based on Matugen Wiki)
# Reference: https://github.com/InioX/matugen/wiki/Usage
OPTIONS="scheme-fidelity\nscheme-fruit-salad\nscheme-expressive\nscheme-monochrome\nscheme-rainbow\nscheme-tonal-spot\nscheme-neutral\nscheme-content"

# 3. Rofi Selection
SELECTED_TYPE=$(echo -e "$OPTIONS" | rofi -dmenu \
    -p "Color Scheme" \
    -conf "$ROFI_CONFIG" \
    -theme-str 'window {width: 400px; height: 350px;} listview {lines: 8;}')

# 4. Apply Changes if selected
if [ ! -z "$SELECTED_TYPE" ]; then
    notify-send "Theming" "Regenerating colors with $SELECTED_TYPE..."
    
    # Call the main theme switcher
    "$SCRIPTS_DIR/theme_switcher.sh" matugen "$CURRENT_WALL" "$SELECTED_TYPE"
fi
