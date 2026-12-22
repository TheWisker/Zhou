#!/bin/dash
case "$1" in
    lock|suspend|hibernate)
        hyprctl eval "pm_action('$1')" >/dev/null 2>&1
        ;;
    restart)
        ironbar bar pm-bar hide >/dev/null 2>&1
        systemctl reboot
        ;;
    shutdown)
        ironbar bar pm-bar hide >/dev/null 2>&1
        systemctl poweroff
        ;;
    exit)
        ironbar bar pm-bar hide >/dev/null 2>&1
        hyprctl dispatch 'hl.dsp.exit()' >/dev/null 2>&1
        ;;
esac
