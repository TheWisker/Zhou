#!/bin/dash
# <====================================================================>

#   ██╗  ██╗██╗   ██╗██████╗ ██████╗ ██╗      ██████╗  ██████╗██╗  ██╗
#   ██║  ██║╚██╗ ██╔╝██╔══██╗██╔══██╗██║     ██╔═══██╗██╔════╝██║ ██╔╝
#   ███████║ ╚████╔╝ ██████╔╝██████╔╝██║     ██║   ██║██║     █████╔╝
#   ██╔══██║  ╚██╔╝  ██╔═══╝ ██╔══██╗██║     ██║   ██║██║     ██╔═██╗
#   ██║  ██║   ██║   ██║     ██║  ██║███████╗╚██████╔╝╚██████╗██║  ██╗
#   ╚═╝  ╚═╝   ╚═╝   ╚═╝     ╚═╝  ╚═╝╚══════╝ ╚═════╝  ╚═════╝╚═╝  ╚═╝

# <====================================================================>
#                          @Author: TheWisker
# <====================================================================>
#                  Hyprlock Telemetry Formatter Script
# <====================================================================>
#  [Variables] Icons:
# <====================================================================>
i_sep='•'
i_caf_on='󰅶'
i_caf_off='󰒲'
i_dnd_on='󰂚'
i_dnd_off='󰂜'
i_usb_ok='󰕓'
i_usb_err='󰕓'
i_vol_on='󰕾'
i_vol_off='󰝟'
i_mic_on='󰍬'
i_mic_off='󰍭'
i_net_eth='󰈀'
i_net_wifi='󰤨'
i_net_off='󰤭'
i_bt_con='󰂱'
i_bt_on='󰂯'
i_bt_off='󰂲'
i_bat_ac='󰚥'
i_bat_chg='󰂄'
i_bat_dis='󰁹'
i_net_rx='󰇚'
i_net_tx='󰕒'
i_usb_lck='󰒘'
i_usb_unl='󰒙'
# <====================================================================>
#  Arguments & Colors
# <====================================================================>
mode="$1"; shift
# <====================================================================>
case "$mode" in 'caffeine'|'usb') action="$1"; shift;; esac
# <====================================================================>
c_pri="#${1}"
c_dim="#${2}"
c_fg="#${3}"
c_ter="#${4}"
c_sec="#${5}"
c_err="#${6}"
# <====================================================================>
c_sep="$c_ter"
# <====================================================================>
#  [Functional] Telemetry:
# <====================================================================>
#  Ensure the USB plug lock watchdog is running
# <====================================================================>
ensure_watchdog() {
    # Get hyprlock PID and check if same as running
    hl_pid="$(pidof -s 'hyprlock')" || return 0
    wd_pid=''
    [ -f '/dev/shm/hl.wd' ] && read -r wd_pid 2>/dev/null < '/dev/shm/hl.wd'
    [ "$wd_pid" = "$hl_pid" ] && return 0
    # Set PID guard
    printf '%s\n' "$hl_pid" > '/dev/shm/hl.wd'
    rm -f '/dev/shm/hyprlock/usb.lock' '/dev/shm/hyprlock/usb.alert' '/dev/shm/usb.lock' '/dev/shm/usb.alert'
    # Detached watchdog: sleeps with 0% CPU until target PID exits
    if [ -n "$hl_pid" ] && kill -0 "$hl_pid" 2>/dev/null; then
        # Use bash to safely close multi-digit FDs (>= 10) inherited from hyprlock popen()
        setsid bash -c '
            for fd in /proc/self/fd/*; do
                fd="${fd##*/}"
                (( fd > 2 )) && eval "exec ${fd}>&-" 2>/dev/null
            done
            # Sleep until hyprlock exits
            tail --pid="$1" -f /dev/null 2>/dev/null
            # Ensure authorization defaults to true
            for hub in /sys/bus/usb/devices/usb*/authorized_default; do
                printf '\''1'\'' > "$hub" 2>/dev/null
            done
            # Remove session files
            rm -fr /dev/shm/hyprlock /dev/shm/usb.lock /dev/shm/usb.alert /dev/shm/net.stat /dev/shm/hl.wd
        ' _ "$hl_pid" </dev/null >/dev/null 2>&1 &
    fi
}
# <====================================================================>
#  [Sequential] Telemetry:
# <====================================================================>
#  Switch on mode
# <====================================================================>
case "$mode" in
    'identity')
        # Parse kernel version, uptime and UID
        LC_ALL='C' awk -v uid="$(id -u)" -v fg="$c_fg" -v pri="$c_pri" -v dim="$c_dim" -v sep="$c_sep" -v isep="$i_sep" '
            NR == 1 {
                sub(/-.*/, "", $1)
                k = $1
            }
            NR == 2 {
                now = systime()
                d  = int($1 / 86400)
                hr = int(($1 % 86400) / 3600)
                m  = int(($1 % 3600) / 60)
                up = (d > 0 ? d "d " : "") (hr > 0 ? hr "h " : "") m "m"
                day_pct = ((strftime("%H", now) * 3600 + strftime("%M", now) * 60 + strftime("%S", now)) / 864)
                printf "<span foreground=\x27%s\x27>\x26lt;\x26lt;</span>  <span foreground=\x27%s\x27>%s</span>  <span foreground=\x27%s\x27>%s</span>  <span foreground=\x27%s\x27>%s</span>  <span foreground=\x27%s\x27>%s</span>  <span foreground=\x27%s\x27>up %s</span>  <span foreground=\x27%s\x27>%s</span>  <span foreground=\x27%s\x27>%.1f%% day</span>  <span foreground=\x27%s\x27>\x26gt;\x26gt;</span>\n", sep, pri, uid, sep, isep, dim, k, sep, isep, dim, up, sep, isep, dim, day_pct, sep
            }
        ' '/proc/sys/kernel/osrelease' '/proc/uptime'
        ;;
    'caffeine')
        # Switch on action
        case "$action" in
            'status')
                # Get caffeine status
                caffine && set -- "$c_pri" "$i_caf_on" || set -- "$c_dim" "$i_caf_off"
                printf '<span foreground=\047%s\047>%s </span>\n' "$1" "$2"
                ;;
            'toggle')
                caffine 'toggle'
                # Update hyprlock UI and sync ironbar raven state
                pkill -USR2 'hyprlock'
                "$HOME/.config/ironbar/scripts/raven.sh" caffine >/dev/null 2>&1 &
                ;;
        esac
        ;;
    'usb')
        # Switch on action
        case "$action" in
            'status')
                # Check what usb authorization defaults to
                auth=''
                [ -f '/sys/bus/usb/devices/usb1/authorized_default' ] && read -r auth 2>/dev/null < '/sys/bus/usb/devices/usb1/authorized_default'
                [ "$auth" = '0' ] && set -- "$c_pri" "$i_usb_lck" || set -- "$c_dim" "$i_usb_unl"
                printf '<span foreground=\047%s\047>%s </span>\n' "$1" "$2"
                ;;
            'unlock')
                # Ensure authorization defaults to true
                for hub in /sys/bus/usb/devices/usb*/authorized_default; do
                    printf '1' > "$hub" 2>/dev/null
                done
                ;;
            'lock')
                # Check if usb authorization defaults to false already
                auth=''
                [ -f '/sys/bus/usb/devices/usb1/authorized_default' ] && read -r auth 2>/dev/null < '/sys/bus/usb/devices/usb1/authorized_default'
                [ "$auth" = '0' ] && exit 0
                ensure_watchdog
                # Ensure authorization defaults to false
                for hub in /sys/bus/usb/devices/usb*/authorized_default; do
                    printf '0' > "$hub" 2>/dev/null
                done
                # Update hyprlock UI
                pkill -USR2 'hyprlock'
                ;;
        esac
        ;;
    'status')
        # Dunst waiting notifications count
        waiting="$(dunstctl count waiting 2>/dev/null || printf '0')"
        [ "${waiting:-0}" -gt 0 ] 2>/dev/null && dunst_str="<span foreground='${c_pri}'>${i_dnd_on}${waiting}</span>" || dunst_str="<span foreground='${c_dim}'>${i_dnd_off}</span>"
        # Reset lock & alert automatically whenever hyprlock has a new PID
        mkdir -p '/dev/shm/hyprlock'
        hl_pid="$(pgrep -xo 'hyprlock')"
        old_pid=''
        [ -f '/dev/shm/hyprlock/usb.pid' ] && read -r old_pid 2>/dev/null < '/dev/shm/hyprlock/usb.pid'
        if [ "$hl_pid" != "$old_pid" ]; then
            rm -fr '/dev/shm/hyprlock/'*
            printf '%s\n' "$hl_pid" > '/dev/shm/hyprlock/usb.pid'
        fi
        # USB port intrusion detection with persistent latch
        if [ ! -f '/dev/shm/hyprlock/usb.alert' ]; then
            usb_cur="$(cat /sys/bus/usb/devices/[0-9]*-[0-9]*/devnum 2>/dev/null)"
            if [ ! -f '/dev/shm/hyprlock/usb.lock' ]; then
                printf '%s\n' "$usb_cur" > '/dev/shm/hyprlock/usb.lock'
            elif [ "$usb_cur" != "$(cat '/dev/shm/hyprlock/usb.lock' 2>/dev/null)" ]; then
                : > '/dev/shm/hyprlock/usb.alert'
            fi
        fi
        [ -f '/dev/shm/hyprlock/usb.alert' ] && usb_str="<span foreground='${c_err}'>${i_usb_err}</span>" || usb_str="<span foreground='${c_dim}'>${i_usb_ok}</span>"
        # Audio output state (muted, 0%, or active percentage)
        sink_vol="$(LC_ALL='C' wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null)"
        case "$sink_vol" in
            *'MUTED'*|*' 0.00'*|*' 0,00'*|'')
                vol_str="<span foreground='${c_dim}'>${i_vol_off}</span>"
                ;;
            *)
                vol="${sink_vol#*' '}"
                vol="${vol%%' '*}"
                vol="${vol%[.,]*}${vol#*[.,]}"
                vol="${vol#${vol%%[!0]*}}"
                vol="${vol:-0}"
                vol_str="<span foreground='${c_fg}'>${i_vol_on} ${vol}%</span>"
                ;;
        esac
        # Microphone state (verify node is not a sink fallback)
        case "$(LC_ALL='C' wpctl inspect @DEFAULT_AUDIO_SOURCE@ 2>/dev/null)" in
            *'media.class = "Audio/Source"'*) src_vol="$(LC_ALL='C' wpctl get-volume @DEFAULT_AUDIO_SOURCE@ 2>/dev/null)";;
            *) src_vol='';;
        esac
        case "$src_vol" in
            *'MUTED'*|*' 0.00'*|*' 0,00'*|'') mic_str="<span foreground='${c_dim}'>${i_mic_off}</span>";;
            *) mic_str="<span foreground='${c_fg}'>${i_mic_on}</span>";;
        esac
        # Active network interface (Ethernet priority over Wi-Fi)
        net_str="<span foreground='${c_err}'>${i_net_off}</span>"
        for iface in /sys/class/net/[ewu]*; do
            carrier=''
            [ -f "${iface}/carrier" ] && read -r carrier 2>/dev/null < "${iface}/carrier"
            if [ "$carrier" = '1' ]; then
                if [ -d "${iface}/wireless" ]; then
                    net_str="<span foreground='${c_fg}'>${i_net_wifi}</span>"
                else
                    net_str="<span foreground='${c_fg}'>${i_net_eth}</span>"
                    break
                fi
            fi
        done
        # Bluetooth status (Off / On / Connected)
        bt_str="<span foreground='${c_dim}'>${i_bt_off}</span>"
        if [ -d '/sys/class/bluetooth/hci0' ] && pgrep -x 'bluetoothd' >/dev/null 2>&1; then
            if bluetoothctl show 2>/dev/null | grep -q 'Powered: yes'; then
                if [ -n "$(bluetoothctl devices Connected 2>/dev/null)" ]; then
                    bt_str="<span foreground='${c_pri}'>${i_bt_con}</span>"
                else
                    bt_str="<span foreground='${c_fg}'>${i_bt_on}</span>"
                fi
            fi
        fi
        # Battery capacity (<25% err, <50% sec, 50-100% pri) or AC fallback
        bat_str="<span foreground='${c_dim}'>${i_bat_ac} </span>"
        for bat in /sys/class/power_supply/BAT*; do
            if [ -f "${bat}/capacity" ]; then
                read -r cap 2>/dev/null < "${bat}/capacity"
                case "$cap" in ''|*[!0-9]*) continue ;; esac
                read -r status 2>/dev/null < "${bat}/status"
                [ "$status" = 'Charging' ] && icon="$i_bat_chg" || icon="$i_bat_dis"
                if [ "$cap" -lt 25 ]; then
                    b_col="$c_err"
                elif [ "$cap" -lt 50 ]; then
                    b_col="$c_sec"
                else
                    b_col="$c_pri"
                fi
                bat_str="<span foreground='${b_col}'>${icon} ${cap}%</span>"
                break
            fi
        done
        sep="<span foreground='${c_sep}'>${i_sep}</span>"
        printf '%s  %s  %s  %s  %s  %s  %s  %s  %s  %s  %s  %s  %s\n' \
            "$dunst_str" "$sep" "$usb_str" "$sep" "$vol_str" "$sep" "$mic_str" "$sep" "$net_str" "$sep" "$bt_str" "$sep" "$bat_str"
        ;;
esac