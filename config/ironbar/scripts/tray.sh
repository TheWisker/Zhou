#!/bin/dash
# <====================================>

#   ████████╗██████╗  █████╗ ██╗   ██╗
#   ╚══██╔══╝██╔══██╗██╔══██╗╚██╗ ██╔╝
#      ██║   ██████╔╝███████║ ╚████╔╝
#      ██║   ██╔══██╗██╔══██║  ╚██╔╝
#      ██║   ██║  ██║██║  ██║   ██║
#      ╚═╝   ╚═╝  ╚═╝╚═╝  ╚═╝   ╚═╝

# <====================================>
#          @Author: TheWisker
# <====================================>
#       Tray Visibility Controller
# <====================================>
#  [Variables] State:
# <====================================>
TIMER_PID_FILE="/dev/shm/ironbar_tray_timer.pid"
ACTION="$1"; TIME="${2:-0}"
# <====================================>
#  [Functions] Tray:
# <====================================>
#  Check if StatusNotifierWatcher has registered items
# <====================================>
has_tray_items() {
    local items="$(busctl --user get-property org.kde.StatusNotifierWatcher /StatusNotifierWatcher org.kde.StatusNotifierWatcher RegisteredStatusNotifierItems 2>/dev/null | awk '{print $2}')"
    echo -n "${items} Items"
    [ -n "$items" ] && [ "$items" != '0' ]
}
# <====================================>
#  Close tray and stop timer
# <====================================>
close_tray() {
    ironbar var set show_tray 0 >/dev/null 2>&1
    ironbar var set tray_icon left.svg >/dev/null 2>&1
    ironbar style remove-class tray-custom 'tray-open' >/dev/null 2>&1
    # Kill timer if any running
    if [ -f "$TIMER_PID_FILE" ]; then
        read -r t_pid 2>/dev/null < "$TIMER_PID_FILE"
        [ -n "$t_pid" ] && kill "$t_pid" 2>/dev/null
        rm -f "$TIMER_PID_FILE"
    fi
}
# <====================================>
#  Open tray and stop timer
# <====================================>
open_tray() {
    # Do nothing if tray is empty
    has_tray_items >/dev/null || return 0
    ironbar var set show_tray 1 >/dev/null 2>&1
    ironbar var set tray_icon right.svg >/dev/null 2>&1
    ironbar style add-class tray-custom 'tray-open' >/dev/null 2>&1
    # Kill any existing timer to prevent premature closing
    if [ -f "$TIMER_PID_FILE" ]; then
        read -r t_pid 2>/dev/null < "$TIMER_PID_FILE"
        [ -n "$t_pid" ] && kill "$t_pid" 2>/dev/null
        rm -f "$TIMER_PID_FILE"
    fi
    # Spawn timer if specified
    if [ "$TIME" -gt '0' ] 2>/dev/null; then
        local token="$$.$(date +%s%N)"
        printf '%s\n' "$token" > "$TIMER_PID_FILE"
        (
            sleep "$TIME"
            cur=''
            [ -f "$TIMER_PID_FILE" ] && read -r cur 2>/dev/null < "$TIMER_PID_FILE"
            [ "$cur" = "$token" ] && close_tray
        ) &
    fi
}
# <====================================>
#  [Sequential] Tray:
# <====================================>
#  Switch on action
# <====================================>
case "$ACTION" in
    "status")
        if has_tray_items; then
            ironbar style add-class tray-custom 'tray-full' >/dev/null 2>&1
        else
            ironbar style remove-class tray-custom 'tray-full' >/dev/null 2>&1
        fi
    ;;
    "toggle")
        # <============================>
        #  Get current state
        # <============================>
        CURRENT_STATE="$(ironbar var get show_tray 2>/dev/null)"
        [ -z "$CURRENT_STATE" ] && CURRENT_STATE="0"
        # Switch on current state
        if [ "$CURRENT_STATE" = "0" ]; then
            open_tray
        else
            close_tray
        fi
    ;;
esac
# <====================================>