#!/bin/bash
# -----------------------------------------------------
# WAYBRIDGE THEME SWITCHER
# -----------------------------------------------------
# Usage: 
#   theme_switcher.sh matugen <path/to/image> [type]
#   theme_switcher.sh preset <preset_name>
#
# Types: scheme-fidelity (default), scheme-fruit-salad, scheme-rainbow, etc.

MODE=$1
ARG2=$2
TYPE=${3:-scheme-fidelity} # Default Matugen type

# Paths
HYPR_COLORS="$HOME/.config/hypr/hypr/colors.conf"
WAYBRIDGE_THEMES="$HOME/.config/waybridge/themes" # Store static presets here
MATUGEN_CONFIG="$HOME/.config/matugen/config.toml"

if [ "$MODE" == "matugen" ]; then
    if [ -z "$ARG2" ]; then
        echo "Error: Image path required for matugen mode."
        exit 1
    fi
    
    echo "Generating colors from $ARG2 with type $TYPE..."
    
    # Run Matugen
    # -i: Image path, -t: Type (scheme), -c: Config path
    matugen image "$ARG2" -t "$TYPE" -c "$MATUGEN_CONFIG"
    
    # Set Wallpaper (Universal using swww)
    swww img "$ARG2" --transition-type grow --transition-pos 0.5,0.5 --transition-step 90

elif [ "$MODE" == "preset" ]; then
    PRESET_FILE="$WAYBRIDGE_THEMES/$ARG2.conf"
    
    if [ ! -f "$PRESET_FILE" ]; then
        echo "Error: Preset '$ARG2' not found in $WAYBRIDGE_THEMES"
        exit 1
    fi
    
    echo "Applying preset $ARG2..."
    
    # Overwrite Hyprland colors
    cp "$PRESET_FILE" "$HYPR_COLORS"
    
    # Note: For presets, you might want to manually copy accompanying waybar/kitty colors 
    # defined in your themes folder to their respective locations in $waybridge.
    
    # Optional: Set a specific wallpaper for the preset if defined in a sidecar file
    # or just keep current.
fi

# -- Reload Compositor & Apps --

# Hyprland
if [ ! -z "$HYPRLAND_INSTANCE_SIGNATURE" ]; then
    hyprctl reload
fi

# Waybar (Signal reload)
pkill -SIGUSR2 waybar

# Rofi (No daemon usually, but if needed)
# pkill -USR1 rofi

# Dunst
dunstctl reload

echo "Theme switched successfully."
