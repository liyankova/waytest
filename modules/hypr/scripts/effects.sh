#!/bin/bash
# -----------------------------------------------------
# HYPRLAND EFFECTS CONTROLLER (PERSISTENT)
# -----------------------------------------------------
# Path: ~/.config/hypr/scripts/hypr_effects.sh

# Files
EFFECTS_FILE="$HOME/.config/hypr/configs/generated/effects.conf"

# Helper to get current Hyprland runtime value
get_opt() {
    hyprctl getoption "$1" | awk 'NR==1{print $2}'
}

# Helper to write the config file
# We rewrite the WHOLE file to ensure consistency.
write_state() {
    local blur=$1
    local shadow=$2
    local anim=$3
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

# 1. Capture Current States (Before Toggle)
CUR_BLUR=$(get_opt "decoration:blur:enabled")
CUR_SHADOW=$(get_opt "decoration:shadow:enabled")
CUR_ANIM=$(get_opt "animations:enabled")
CUR_OPAC=$(get_opt "decoration:active_opacity") # Float

case "$1" in
    "--blur")
        if [ "$CUR_BLUR" = 1 ]; then
            NEW_BLUR="false"; MSG="OFF"; hyprctl keyword decoration:blur:enabled 0
        else
            NEW_BLUR="true"; MSG="ON"; hyprctl keyword decoration:blur:enabled 1
        fi
        # Write state (keep others same)
        # Note: We translate 1/0 to true/false for config file readability
        SHADOW_BOOL=$([ "$CUR_SHADOW" = 1 ] && echo "true" || echo "false")
        ANIM_BOOL=$([ "$CUR_ANIM" = 1 ] && echo "true" || echo "false")
        write_state "$NEW_BLUR" "$SHADOW_BOOL" "$ANIM_BOOL" "$CUR_OPAC" "$CUR_OPAC"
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
        write_state "$BLUR_BOOL" "$NEW_SHADOW" "$ANIM_BOOL" "$CUR_OPAC" "$CUR_OPAC"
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
        write_state "$BLUR_BOOL" "$SHADOW_BOOL" "$NEW_ANIM" "$CUR_OPAC" "$CUR_OPAC"
        notify-send -r 994 "Effects" "Animations: $MSG (Saved)"
        ;;

    "--opacity")
        # Logic: Toggle between 1.0 (Opaque) and 0.9 (Trans)
        IS_OPAQUE=$(echo "$CUR_OPAC >= 1.0" | bc -l)
        
        if [ "$IS_OPAQUE" -eq 1 ]; then
            NEW_OPAC="0.9"
            MSG="Transparent"
        else
            NEW_OPAC="1.0"
            MSG="Opaque"
        fi
        
        # Apply Runtime
        hyprctl --batch "keyword decoration:active_opacity $NEW_OPAC; keyword decoration:inactive_opacity $NEW_OPAC"
        
        # Write Persistence
        BLUR_BOOL=$([ "$CUR_BLUR" = 1 ] && echo "true" || echo "false")
        SHADOW_BOOL=$([ "$CUR_SHADOW" = 1 ] && echo "true" || echo "false")
        ANIM_BOOL=$([ "$CUR_ANIM" = 1 ] && echo "true" || echo "false")
        write_state "$BLUR_BOOL" "$SHADOW_BOOL" "$ANIM_BOOL" "$NEW_OPAC" "$NEW_OPAC"
        
        notify-send -r 993 "Effects" "Opacity: $MSG (Saved)"
        ;;

    "--gamemode")
        # GAMEMODE IS TEMPORARY (Does not write to file)
        # This ensures when you exit gamemode (reload), your previous saved prefs return.
        if [ "$CUR_ANIM" = 1 ]; then
            hyprctl --batch "\
                keyword animations:enabled 0;\
                keyword decoration:shadow:enabled 0;\
                keyword decoration:blur:enabled 0;\
                keyword general:gaps_in 0;\
                keyword general:gaps_out 0;\
                keyword general:border_size 1;\
                keyword decoration:rounding 0"
            notify-send -r 995 "Gamemode" "ACTIVATED (Volatile)"
        else
            # Reload config loads 'effects.conf', restoring your preferred Blur/Shadow settings!
            hyprctl reload
            notify-send -r 995 "Gamemode" "DEACTIVATED (Restored Prefs)"
        fi
        ;;
        
    *)
        echo "Usage: $0 [--blur | --opacity | --shadow | --animations | --gamemode]"
        exit 1
        ;;
esac
