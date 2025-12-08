#!/bin/bash
# Path: ~/.config/waybridge/scripts/powermenu.sh

ROFI_CONFIG="$HOME/.config/waybridge/rofi/config.rasi"

# Options
lock="🔒 Lock"
logout="🚪 Logout"
reboot="🔄 Reboot"
shutdown="⏻ Shutdown"

# Rofi Command
chosen=$(echo -e "$lock\n$logout\n$reboot\n$shutdown" | rofi -dmenu -p "Power" -conf "$ROFI_CONFIG" -theme-str 'window {width: 300px; height: 250px;}')

case "$chosen" in
    "$lock")
        # Universal lock command (checks what's available)
        if command -v hyprlock &> /dev/null; then
            hyprlock
        elif command -v swaylock &> /dev/null; then
            swaylock
        fi
        ;;
    "$logout")
        loginctl terminate-user $USER
        ;;
    "$reboot")
        systemctl reboot
        ;;
    "$shutdown")
        systemctl poweroff
        ;;
esac
