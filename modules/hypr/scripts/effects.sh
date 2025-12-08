#!/bin/bash
# -----------------------------------------------------
# HYPRLAND EFFECTS CONTROLLER (PERSISTENT)
# -----------------------------------------------------
# Path: ~/.config/hypr/scripts/hypr_effects.sh
# Usage: hypr_effects.sh [--blur | --shadow | --animations]

# Files
EFFECTS_FILE="$HOME/.config/hypr/configs/generated/effects.conf"

# Helper to get current Hyprland runtime value
get_opt() {
    hyprctl getoption "$1" | awk 'NR==1{print $2}'
}

# Helper to write the config file
write_state() {
    local blur=$1
    local shadow=$2
    local anim=$3
    # We maintain current opacity state instead of toggling it
    local opac_act=$4
    local opac_inact=$5

    cat > "$EFFECTS_FILE" <<EOF
# Persisted User Preferences
decoration {
    blur {
        enabled = $blur
    }
    shadow {
        enabled = $shadow
    }
    active_opacity = $opac_act
    inactive_opacity = $opac_inact
}

animations {
    enabled = $anim
}
EOF
}

# --- MAIN LOGIC ---

# 1. Capture Current States
CUR_BLUR=$(get_opt "decoration:blur:enabled")
CUR_SHADOW=$(get_opt "decoration:shadow:enabled")
CUR_ANIM=$(get_opt "animations:enabled")
CUR_OPAC_ACT=$(get_opt "decoration:active_opacity")
CUR_OPAC_INACT=$(get_opt "decoration:inactive_opacity")

case "$1" in
    "--blur")
        if [ "$CUR_BLUR" = 1 ]; then
            NEW_BLUR="false"; MSG="OFF"; hyprctl keyword decoration:blur:enabled 0
        else
            NEW_BLUR="true"; MSG="ON"; hyprctl keyword decoration:blur:enabled 1
        fi
        
        SHADOW_BOOL=$([ "$CUR_SHADOW" = 1 ] && echo "true" || echo "false")
        ANIM_BOOL=$([ "$CUR_ANIM" = 1 ] && echo "true" || echo "false")
        
        write_state "$NEW_BLUR" "$SHADOW_BOOL" "$ANIM_BOOL" "$CUR_OPAC_ACT" "$CUR_OPAC_INACT"
        notify-send -r 991 "Effects" "Blur: $MSG (Saved)"
        ;;

    "--shadow")
        if [ "$CUR_SHADOW" = 1 ]; then
            NEW_SHADOW="false"; MSG="OFF"; hyprctl keyword decoration:shadow:enabled 0
        else
            NEW_SHADOW="true"; MSG="ON"; hyprctl keyword decoration:shadow:enabled 1
        fi
        
        BLUR_BOOL=$([ "$CUR_BLUR" = 1 ] && echo "true" || echo "false")
        ANIM_BOOL=$([ "$CUR_ANIM" = 1 ] && echo "true" || echo "false")
        
        write_state "$BLUR_BOOL" "$NEW_SHADOW" "$ANIM_BOOL" "$CUR_OPAC_ACT" "$CUR_OPAC_INACT"
        notify-send -r 992 "Effects" "Shadow: $MSG (Saved)"
        ;;

    "--animations")
        if [ "$CUR_ANIM" = 1 ]; then
            NEW_ANIM="false"; MSG="OFF"; hyprctl keyword animations:enabled 0
        else
            NEW_ANIM="true"; MSG="ON"; hyprctl keyword animations:enabled 1
        fi
        
        BLUR_BOOL=$([ "$CUR_BLUR" = 1 ] && echo "true" || echo "false")
        SHADOW_BOOL=$([ "$CUR_SHADOW" = 1 ] && echo "true" || echo "false")
        
        write_state "$BLUR_BOOL" "$SHADOW_BOOL" "$NEW_ANIM" "$CUR_OPAC_ACT" "$CUR_OPAC_INACT"
        notify-send -r 994 "Effects" "Animations: $MSG (Saved)"
        ;;
        
    *)
        echo "Usage: $0 [--blur | --shadow | --animations]"
        exit 1
        ;;
esac
