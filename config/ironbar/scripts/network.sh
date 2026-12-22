#!/bin/dash
# <================================================================>

#   ███╗   ██╗███████╗████████╗██╗    ██╗ ██████╗ ██████╗ ██╗  ██╗
#   ████╗  ██║██╔════╝╚══██╔══╝██║    ██║██╔═══██╗██╔══██╗██║ ██╔╝
#   ██╔██╗ ██║█████╗     ██║   ██║ █╗ ██║██║   ██║██████╔╝█████╔╝
#   ██║╚██╗██║██╔══╝     ██║   ██║███╗██║██║   ██║██╔══██╗██╔═██╗
#   ██║ ╚████║███████╗   ██║   ╚███╔███╔╝╚██████╔╝██║  ██║██║  ██╗
#   ╚═╝  ╚═══╝╚══════╝   ╚═╝    ╚══╝╚══╝  ╚═════╝ ╚═╝  ╚═╝╚═╝  ╚═╝

# <================================================================>
#                         @Author: TheWisker
# <================================================================>
#                   Minimal Network Polling Script
# <================================================================>
#  [Variables] Icons:
# <================================================================>
ICON_ETH='󰈀'; ICON_WIFI='󰤨'; ICON_OFF='󰤭'
# <================================================================>
#  [Sequential] Network:
# <================================================================>
#  Switch on action
# <================================================================>
case "$1" in
    "status")
        PREV_NET=''; PREV_BT=''
        # <========================================================>
        #  Loop indefinitely
        # <========================================================>
        while true; do
        # <========================================================>
        #  Default state is offline
        # <========================================================>
        OUTPUT_STR="$ICON_OFF"; NET_CLS='0'; BT_CLS='0'
        # <========================================================>
        #  Iterate over available interfaces (ethernet, wifi, usb)
        # <========================================================>
        for iface in /sys/class/net/[ewu]*; do
            # Skip if glob fails
            [ -e "$iface" ] || continue
            carrier=''
            # Suppress errors if carrier file doesn't exist or is unreadable
            [ -f "${iface}/carrier" ] && read -r carrier 2>/dev/null < "${iface}/carrier"

            if [ "$carrier" = '1' ]; then
                NET_CLS='1'
                if [ -d "${iface}/wireless" ]; then
                    OUTPUT_STR="$ICON_WIFI"
                    # Do not break here, an Ethernet interface might be evaluated next
                else
                    OUTPUT_STR="$ICON_ETH"
                    # Ethernet has priority, break immediately if found
                    break
                fi
            fi
        done
        # <========================================================>
        #  Check Bluetooth status efficiently
        # <========================================================>
        if command -v bluetoothctl >/dev/null 2>&1; then
            bluetoothctl devices Connected 2>/dev/null | grep -q . 1>&2 2>/dev/null && BT_CLS='1'
        fi
        # <========================================================>
        # Output & Variables for Ironbar
        # <========================================================>
        printf '%s\n' "$OUTPUT_STR"
        if [ "$NET_CLS" != "$PREV_NET" ]; then
            if [ "$NET_CLS" = '0' ]; then
                ironbar style add-class comms-custom 'net-off' >/dev/null 2>&1
            else
                ironbar style remove-class comms-custom 'net-off' >/dev/null 2>&1
            fi
            PREV_NET="$NET_CLS"
        fi
        if [ "$BT_CLS" != "$PREV_BT" ]; then
            if [ "$BT_CLS" = '1' ]; then
                ironbar style add-class comms-custom 'bt-on' >/dev/null 2>&1
            else
                ironbar style remove-class comms-custom 'bt-on' >/dev/null 2>&1
            fi
            PREV_BT="$BT_CLS"
        fi
        sleep 2;
        # <========================================================>
        done
        # <========================================================>
    ;;
    "iwgtk"|"impala")
        if command -v impala >/dev/null 2>&1; then
            kitty -o confirm_os_window_close=0 --class impala --title impala -e impala &
        elif command -v iwgtk >/dev/null 2>&1; then
            iwgtk &
        fi
    ;;
esac
# <================================================================>