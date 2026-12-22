#!/bin/dash
# <======================================================>

#    ██████╗ █████╗ ██╗   ██╗ █████╗ ███████╗██╗██╗  ██╗
#   ██╔════╝██╔══██╗██║   ██║██╔══██╗██╔════╝██║██║ ██╔╝
#   ██║     ███████║██║   ██║███████║███████╗██║█████╔╝
#   ██║     ██╔══██║╚██╗ ██╔╝██╔══██║╚════██║██║██╔═██╗
#   ╚██████╗██║  ██║ ╚████╔╝ ██║  ██║███████║██║██║  ██╗
#    ╚═════╝╚═╝  ╚═╝  ╚═══╝  ╚═╝  ╚═╝╚══════╝╚═╝╚═╝  ╚═╝

# <======================================================>
#                   @Author: TheWisker
# <======================================================>
#              Cavasik Ironbar Daemon Script
# <======================================================>
#  [Lock] Single instance enforcement:
# <======================================================>
exec 9>"/dev/shm/cavasik_daemon.lock"
if ! flock -n 9; then
    exit 0
fi
# <======================================================>
#  [Variables] Caches & Fallback:
# <======================================================>
CACHE_CAVA='/dev/shm/cavasik_cava.pid'
CACHE_PERCENT='/dev/shm/cavasik_percent.pid'
CACHE_ART='/dev/shm/cavasik_art.png'
CACHE_URL='/dev/shm/cavasik_art.url'
FALLBACK_ART="$HOME/.config/matugen/out/images/vinyl.svg"
WATCHDOG_PID=''
# <======================================================>
#  [Functions] Cavasik:
# <======================================================>
#  Start Cava if not running
# <======================================================>
start_cava() {
    # Check if cava is already running via RAM PID
    if [ -f "$CACHE_CAVA" ]; then
        read -r c_pid 2>/dev/null < "$CACHE_CAVA"
        [ -n "$c_pid" ] && [ -d "/proc/$c_pid" ] && return 0
    fi
    # Get active sink monitor (wait briefly if PipeWire is still initializing)
    local sink='' tries=0
    while [ "$tries" -lt 10 ]; do
        sink="$(pactl get-default-sink 2>/dev/null)"
        [ -n "$sink" ] && [ "$sink" != '@DEFAULT_SINK@' ] && break
        tries=$((tries + 1))
        sleep 0.3
    done
    ACTIVE_SINK="${sink}.monitor"
    # Write Cava config to RAM
    cat <<EOF > /tmp/cavasik_raw.conf
[general]
framerate = 30
bars = 36
[input]
method = pulse
source = $ACTIVE_SINK
[output]
method = raw
raw_target = /dev/shm/ironbar_cava
data_format = ascii
ascii_max_range = 1000
[smoothing]
monstercat = 1
noise_reduction = 85
EOF
    # Start Cava directly
    cava -p /tmp/cavasik_raw.conf >/dev/null 2>&1 &
    printf '%s\n' "$!" > "$CACHE_CAVA"
}
# <======================================================>
#  Start percentage loop if not running
# <======================================================>
start_percent_loop() {
    if [ -f "$CACHE_PERCENT" ]; then
        read -r p_pid 2>/dev/null < "$CACHE_PERCENT"
        [ -n "$p_pid" ] && [ -d "/proc/$p_pid" ] && return 0
    fi
    (
        tab="$(printf '\t')"
        while true; do
            # Get position and length in one IPC call
            raw="$(playerctl metadata --format "{{position}}${tab}{{mpris:length}}" 2>/dev/null)"
            POS="${raw%%"$tab"*}"
            LEN="${raw#*"$tab"}"
            # Compute percentage completed and set it in Ironbar
            case "$POS:$LEN" in
                ''|*:|*[!0-9.]*:*|*:''|*:*[!0-9]*) ;;
                *)
                    if [ "$LEN" -gt 0 ] 2>/dev/null; then
                        PERCENT="$(awk -v p="$POS" -v l="$LEN" 'BEGIN { printf "%.2f", (p / (l / 1000000)) * 100 }')"
                        ironbar var set media_percent "$PERCENT" >/dev/null 2>&1
                    fi
                    ;;
            esac
            sleep 2
        done
    ) &
    printf '%s\n' "$!" > "$CACHE_PERCENT"
}
# <======================================================>
#  Stop the percentage loop
# <======================================================>
stop_percent_loop() {
    if [ -f "$CACHE_PERCENT" ]; then
        read -r p_pid 2>/dev/null < "$CACHE_PERCENT"
        [ -n "$p_pid" ] && kill "$p_pid" 2>/dev/null
        rm -f "$CACHE_PERCENT"
    fi
}
# <======================================================>
#  Get and update metadata
# <======================================================>
update_metadata() {
    tab="$(printf '\t')"
    raw="$(playerctl metadata --format "{{ title }}${tab}{{ artist }}${tab}{{ mpris:artUrl }}" 2>/dev/null)"
    TITLE="${raw%%"$tab"*}"
    rest="${raw#*"$tab"}"
    ARTIST="${rest%%"$tab"*}"
    ART="${rest#*"$tab"}"
    if [ -n "$ART" ]; then
        old_hash=''
        new_hash=''
        [ -f "$CACHE_URL" ] && read -r old_hash 2>/dev/null < "$CACHE_URL"
        case "$ART" in
            'file://'*)
                new_hash="$(md5sum "${ART#file://}" 2>/dev/null)"
                ;;
            'http://'*|'https://'*)
                curl -sL --max-time 2 "$ART" > "${CACHE_ART}.raw.$$" 2>/dev/null
                new_hash="$(md5sum "${CACHE_ART}.raw.$$" 2>/dev/null)"
                ;;
            'data:image/'*';base64,'*)
                printf '%s' "${ART#*;base64,}" | base64 -d > "${CACHE_ART}.raw.$$" 2>/dev/null
                new_hash="$(md5sum "${CACHE_ART}.raw.$$" 2>/dev/null)"
                ;;
        esac
        new_hash="${new_hash%% *}"
        target_art="${CACHE_ART}_${new_hash}.png"
        if [ -n "$new_hash" ] && { [ "$new_hash" != "$old_hash" ] || [ ! -f "$target_art" ]; }; then
            [ -f "${CACHE_ART}.raw.$$" ] && src_img="${CACHE_ART}.raw.$$" || src_img="${ART#file://}"
            ffmpeg -y -loglevel quiet -i "$src_img" \
                -vf 'crop=min(iw\,ih):min(iw\,ih)' -frames:v 1 \
                -f image2 -c:v png "${CACHE_ART}.$$" 2>/dev/null
            if [ -f "${CACHE_ART}.$$" ]; then
                mv -f "${CACHE_ART}.$$" "$target_art"
                [ -n "$old_hash" ] && [ "$old_hash" != "$new_hash" ] && rm -f "${CACHE_ART}_${old_hash}.png"
                printf '%s\n' "$new_hash" > "$CACHE_URL"
            fi
        fi
        rm -f "${CACHE_ART}.raw.$$"
        [ -n "$new_hash" ] && [ -f "$target_art" ] && ART="$target_art" || ART="$FALLBACK_ART"
    else
        [ "${1:-0}" -lt 3 ] && (
            sleep 2
            update_metadata "$(( ${1:-0} + 1 ))"
        ) &
        ART="$FALLBACK_ART"
    fi
    ironbar var set media_title "$TITLE" >/dev/null 2>&1
    ironbar var set media_artist "$ARTIST" >/dev/null 2>&1
    ironbar var set media_art "$ART" >/dev/null 2>&1
}
# <======================================================>
#  Stop the all loops cleanly reading from RAM PIDs
# <======================================================>
stop_all() {
    ironbar var set media_active 0 >/dev/null 2>&1
    # Get PID from file and kill
    if [ -f "$CACHE_PERCENT" ]; then
        read -r p_pid 2>/dev/null < "$CACHE_PERCENT"
        [ -n "$p_pid" ] && kill "$p_pid" 2>/dev/null
        rm -f "$CACHE_PERCENT"
    fi
    # Get PID from file and kill
    if [ -f "$CACHE_CAVA" ]; then
        read -r c_pid 2>/dev/null < "$CACHE_CAVA"
        [ -n "$c_pid" ] && kill "$c_pid" 2>/dev/null
        rm -f "$CACHE_CAVA"
    fi
    pkill -f /tmp/cavasik_raw.conf 2>/dev/null
    ironbar var set media_percent 0 >/dev/null 2>&1
    rm -f /dev/shm/ironbar_cava "${CACHE_ART}"_*.png "$CACHE_URL"
}
# <======================================================>
#  Aggressive cleanup for subshells
# <======================================================>
cleanup() {
    # Ignore signals to prevent recursive traps
    trap '' INT TERM EXIT
    stop_all
    [ -n "$WATCHDOG_PID" ] && kill "$WATCHDOG_PID" 2>/dev/null
    # Recursive search & destroy: kill all direct child subshells
    for child in $(pgrep -P $$ 2>/dev/null); do
        # Kill grandchildren (e.g. playerctl stuck in pipeline)
        pkill -P "$child" 2>/dev/null
        kill "$child" 2>/dev/null
    done
}
# <======================================================>
#  [Sequential] Cavasik:
# <======================================================>
#  Ensure no orphans on exit
# <======================================================>
trap 'cleanup; exit 0' INT TERM EXIT
# <======================================================>
#  Watchdog to ensure we bound to ironbar lifecycle
# <======================================================>
(
    while true; do
        if ! pgrep -x ironbard >/dev/null && ! pidof -s ironbar >/dev/null; then
            kill -TERM $$ 2>/dev/null
            exit 0
        fi
        sleep 5
    done
) &
WATCHDOG_PID=$!
# <======================================================>
#  Listen blocking to changes in MPRIS status
# <======================================================>
# Executed in background so 'wait' can catch interruptions instantly
(
    update_metadata
    while true; do
        playerctl status --follow 2>/dev/null | while read -r STATUS; do
            update_metadata
            case "$STATUS" in
                "Playing")
                    ironbar var set media_active 1 >/dev/null 2>&1
                    ironbar var set media_state "Playing" >/dev/null 2>&1
                    ironbar var set media_icon "󰏤" >/dev/null 2>&1
                    start_cava; start_percent_loop
                ;;
                "Paused"|"Stopped")
                    ironbar var set media_active 1 >/dev/null 2>&1
                    ironbar var set media_state "Paused" >/dev/null 2>&1
                    ironbar var set media_icon "󰐊" >/dev/null 2>&1
                    start_cava; stop_percent_loop
                    ;;
                *)
                    ironbar var set media_state "Stopped" >/dev/null 2>&1
                    stop_all
                ;;
            esac
        done
        stop_all; sleep 2
    done
) &
LISTENER_PID=$!
# Wait indefinitely until all childs die
wait "$LISTENER_PID"
# <======================================================>