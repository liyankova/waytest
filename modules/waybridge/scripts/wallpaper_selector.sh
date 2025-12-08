#!/bin/bash

WALLPAPER_DIR="$HOME/Pictures/wallpapers/hololive"
SCRIPT_APPLY="$HOME/.config/waybridge/scripts/theme_apply.sh"

# Safety check
if [ ! -d "$WALLPAPER_DIR" ]; then
    notify-send "Error" "Wallpaper directory not found"
    exit 1
fi

# Generate list for Rofi with icons
# Format: filename\0icon\x1ffull_path
list_wallpapers() {
    find "$WALLPAPER_DIR" -type f \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.webp" \) | sort | while read -r file; do
        filename=$(basename "$file")
        echo -en "$filename\0icon\x1f$file\n"
    done
}

# Show Rofi
# -show-icons: force icon display
# -dmenu: read from stdin
SELECTED=$(list_wallpapers | rofi -dmenu -i -p "Wallpaper" -show-icons)

# Check selection
if [ -z "$SELECTED" ]; then
    exit 0
fi

FULL_PATH="$WALLPAPER_DIR/$SELECTED"

if [ -x "$SCRIPT_APPLY" ]; then
    "$SCRIPT_APPLY" "$FULL_PATH"
else
    notify-send "Error" "Apply script not found or not executable"
fi
