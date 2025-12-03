#!/bin/bash
# -----------------------------------------------------
# WAYBRIDGE THEME SWITCHER
# -----------------------------------------------------
# Path: ~/.config/waybridge/scripts/theme_switcher.sh

MODE=$1
ARG2=$2
TYPE=${3:-scheme-fidelity} 

# Paths
HYPR_COLORS="$HOME/.config/hypr/configs/colors.conf"
WAYBRIDGE_THEMES="$HOME/.config/waybridge/themes"
MATUGEN_CONFIG="$HOME/.config/matugen/config.toml"

if [ "$MODE" == "matugen" ]; then
    if [ -z "$ARG2" ]; then
        echo "Error: Image path required."
        exit 1
    fi
    
    # 1. SET WALLPAPER FIRST (Prioritas Utama)
    # Kita set wallpaper duluan agar user langsung melihat perubahan visual
    # meskipun nanti Matugen gagal generate warna.
    echo "Setting wallpaper: $ARG2"
    swww img "$ARG2" --transition-type grow --transition-pos 0.5,0.5 --transition-step 90
    
    # 2. GENERATE COLORS (Fail-Safe)
    echo "Generating colors with type $TYPE..."
    
    # Coba generate dengan tipe yang diminta
    if ! matugen image "$ARG2" -t "$TYPE" -c "$MATUGEN_CONFIG"; then
        notify-send -u low "Matugen Warning" "Failed to generate '$TYPE' scheme (colors too minimal?). Falling back to 'scheme-fidelity'."
        
        # Fallback ke fidelity atau monochrome jika gagal (biasanya aman untuk gambar minimalis)
        matugen image "$ARG2" -t "scheme-fidelity" -c "$MATUGEN_CONFIG" || \
        matugen image "$ARG2" -t "scheme-monochrome" -c "$MATUGEN_CONFIG"
    fi

elif [ "$MODE" == "preset" ]; then
    PRESET_FILE="$WAYBRIDGE_THEMES/$ARG2.conf"
    
    if [ ! -f "$PRESET_FILE" ]; then
        echo "Error: Preset '$ARG2' not found"
        exit 1
    fi
    
    cp "$PRESET_FILE" "$HYPR_COLORS"
    # Logic untuk load wallpaper khusus preset bisa ditambah di sini
fi

# -- Reload Compositor & Apps --
# Reload Hyprland Colors
if [ ! -z "$HYPRLAND_INSTANCE_SIGNATURE" ]; then
    hyprctl reload
fi

# Reload Waybar
pkill -SIGUSR2 waybar

# Reload Dunst
dunstctl reload

echo "Done."
