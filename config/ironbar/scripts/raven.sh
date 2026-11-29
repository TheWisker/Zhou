#!/bin/dash
# <=============================================>

#   ██████╗  █████╗ ██╗   ██╗███████╗███╗   ██╗
#   ██╔══██╗██╔══██╗██║   ██║██╔════╝████╗  ██║
#   ██████╔╝███████║██║   ██║█████╗  ██╔██╗ ██║
#   ██╔══██╗██╔══██║╚██╗ ██╔╝██╔══╝  ██║╚██╗██║
#   ██║  ██║██║  ██║ ╚████╔╝ ███████╗██║ ╚████║
#   ╚═╝  ╚═╝╚═╝  ╚═╝  ╚═══╝  ╚══════╝╚═╝  ╚═══╝

# <=============================================>
#               @Author: TheWisker
# <=============================================>
#           Raven Control Center Script
# <=============================================>
#  [Variables] Args:
# <=============================================>
SERVICE="$1"; ACTION="$2"
# <=============================================>
#  [Functions] Raven:
# <=============================================>
#  Update ironbar's dunst state
# <=============================================>
update_dunst() {
    if [ "$(dunstctl is-paused 2>/dev/null)" = 'true' ]; then
        ironbar style add-class raven-custom 'dnd-on' >/dev/null 2>&1
        ironbar var set raven_dnd '󰂛' >/dev/null 2>&1
    else
        ironbar style remove-class raven-custom 'dnd-on' >/dev/null 2>&1
        ironbar var set raven_dnd '󰂚' >/dev/null 2>&1
    fi
}
# <=============================================>
#  Update ironbar's caffine state
# <=============================================>
update_caffine() {
    if caffine >/dev/null 2>&1; then
        ironbar style add-class raven-custom 'caffine-on' >/dev/null 2>&1
        ironbar var set raven_caffine '󰅶' >/dev/null 2>&1
    else
        ironbar style remove-class raven-custom 'caffine-on' >/dev/null 2>&1
        ironbar var set raven_caffine '󰒲' >/dev/null 2>&1
    fi
}
# <=============================================>
#  Update ironbar's hyprsunset state
# <=============================================>
update_night() {
    sleep 0.2
    if pidof -s hyprsunset >/dev/null; then
        ironbar style add-class raven-custom 'night-on' >/dev/null 2>&1
        ironbar var set raven_night '󰖔' >/dev/null 2>&1
    else
        ironbar style remove-class raven-custom 'night-on' >/dev/null 2>&1
        ironbar var set raven_night '󰃠' >/dev/null 2>&1
    fi
}
# <=============================================>
#  Update ironbar's state
# <=============================================>
update_all() {
    update_dunst
    update_caffine
    update_night
}
# <=============================================>
#  [Sequential] Raven:
# <=============================================>
case "$SERVICE" in
    "dunst")
        [ "$ACTION" = "toggle" ] && dunstctl set-paused toggle
        update_dunst
        ;;
    "caffine")
        [ "$ACTION" = "toggle" ] && caffine toggle
        update_caffine
        ;;
    "hyprsunset")
        if [ "$ACTION" = "toggle" ]; then
            if pidof -s hyprsunset >/dev/null; then
                hyprctl hyprsunset identity >/dev/null 2>&1
                killall hyprsunset >/dev/null 2>&1
            else
                hyprsunset >/dev/null 2>&1 &
            fi
        fi
        update_night
        ;;
    "update"|*) update_all;;
esac
# <=============================================>