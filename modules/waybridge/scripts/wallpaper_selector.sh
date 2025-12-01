#!/bin/bash
# Path: ~/.config/waybridge/scripts/wallpaper_selector.sh

# Config
WALL_DIR="$HOME/Pictures/wallpapers"
ROFI_CONFIG="$HOME/.config/waybridge/rofi/config.rasi"
SCRIPTS_DIR="$HOME/.config/waybridge/scripts"

# Matugen Types
SCHEME_OPTIONS="scheme-fidelity\nscheme-fruit-salad\nscheme-expressive\nscheme-monochrome\nscheme-rainbow\nscheme-tonal-spot"

# 1. Select Wallpaper
SELECTED_WALL=$(find "$WALL_DIR" -type f \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.webp" \) -printf "%f\n" | sort | \
    rofi -dmenu -i -p "Wallpaper" -conf "$ROFI_CONFIG" -theme-str 'window {width: 500px;} listview {lines: 8;}')

if [ -z "$SELECTED_WALL" ]; then exit 0; fi

FULL_PATH="$WALL_DIR/$SELECTED_WALL"

# 2. Select Scheme (Chained Menu)
SELECTED_SCHEME=$(echo -e "$SCHEME_OPTIONS" | rofi -dmenu \
    -p "Select Style" \
    -mesg "Selected: $SELECTED_WALL" \
    -conf "$ROFI_CONFIG" \
    -theme-str 'window {width: 400px; height: 300px;}')

# Default to fidelity if user presses Esc on scheme menu but picked a wall
if [ -z "$SELECTED_SCHEME" ]; then 
    SELECTED_SCHEME="scheme-fidelity"
fi

# 3. Apply
"$SCRIPTS_DIR/theme_switcher.sh" matugen "$FULL_PATH" "$SELECTED_SCHEME"

notify-send "Wallpaper Set" "$SELECTED_WALL ($SELECTED_SCHEME)" -i "$FULL_PATH"
