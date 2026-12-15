#!/bin/sh
# Power menu for the waybar power button
choice=$(printf '%s\n' '󰒲  Suspend' '󰍃  Log out' '󰜉  Reboot' '󰐥  Shut down' |
    rofi -dmenu -i -p Power -theme-str 'window { width: 300px; } listview { lines: 4; }')
case "$choice" in
    *Suspend) systemctl suspend ;;
    *"Log out") hyprctl dispatch 'hl.dsp.exit()' ;;
    *Reboot) systemctl reboot ;;
    *"Shut down") systemctl poweroff ;;
esac
