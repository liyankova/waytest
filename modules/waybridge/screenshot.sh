#!/bin/bash
# Path: ~/.config/waybridge/scripts/screenshot.sh
# Usage: screenshot.sh [full|area]

TYPE=$1
DIR="$HOME/Pictures/Screenshots"
FILE="Screenshot_$(date +%Y%m%d_%H%M%S).png"
SAVE_PATH="$DIR/$FILE"

mkdir -p "$DIR"

if [ "$TYPE" == "area" ]; then
    # Slurp for selection, Grim for capture
    GEOM=$(slurp)
    # Check if user cancelled slurp (empty geometry)
    if [ -z "$GEOM" ]; then exit 0; fi
    grim -g "$GEOM" "$SAVE_PATH"
else
    # Fullscreen fallback
    grim "$SAVE_PATH"
fi

# Copy to clipboard
wl-copy < "$SAVE_PATH"

# Send Notification with thumbnail
notify-send "Screenshot Saved" "Copied to clipboard: $FILE" -i "$SAVE_PATH"
