#!/bin/bash
# Path: ~/.config/hypr/scripts/gamemode.sh
# Ref: https://wiki.hypr.land/Configuring/Uncommon-tips--tricks/#gamemode

HYPRGAMEMODE=$(hyprctl getoption animations:enabled | awk 'NR==1{print $2}')

if [ "$HYPRGAMEMODE" = 1 ] ; then
    # Turn OFF decorations
    hyprctl --batch "\
        keyword animations:enabled 0;\
        keyword decoration:shadow:enabled 0;\
        keyword decoration:blur:enabled 0;\
        keyword general:gaps_in 0;\
        keyword general:gaps_out 0;\
        keyword general:border_size 1;\
        keyword decoration:rounding 0"
    notify-send "Gamemode Active" "Animations & Blur disabled" 
    exit
else
    # Turn ON decorations (Reload config to restore defaults)
    hyprctl reload
    notify-send "Gamemode Deactivated" "Normal mode restored"
fi
