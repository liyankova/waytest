#!/bin/bash
# Usage: 
# ./theme_switcher.sh matugen /path/to/img [type]
# ./theme_switcher.sh preset preset_filename

MODE=$1
ARG2=$2
TYPE=${3:-scheme-fidelity} # Default Matugen type

MATUGEN_COLORS="$HOME/.config/hypr/matugen/colors.conf"
THEMES_DIR="$HOME/.config/hypr/themes"

if [ "$MODE" == "matugen" ]; then
    if [ -z "$ARG2" ]; then
        echo "Error: Wallpaper path required for matugen mode."
        exit 1
    fi
    # Generate colors using Matugen to colors.conf
    matugen image "$ARG2" -t "$TYPE"
    
    # Update Wallpaper (swww)
    swww img "$ARG2" --transition-type grow --transition-pos 0.5,0.5 --transition-step 90

elif [ "$MODE" == "preset" ]; then
    if [ ! -f "$THEMES_DIR/$ARG2.conf" ]; then
        echo "Error: Preset '$ARG2' not found in $THEMES_DIR"
        exit 1
    fi
    # Overwrite colors.conf with static preset
    cp "$THEMES_DIR/$ARG2.conf" "$MATUGEN_COLORS"
    
    # Optional: Set a solid color wallpaper or specific image for preset
    # swww img ...
fi

# Reload Hyprland to apply new variables
hyprctl reload

# Reload Waybar/Dunst (If they use the colors via file sourcing/templating)
# This part depends on how advanced we setup waybar templates.
pkill -SIGUSR2 waybar
