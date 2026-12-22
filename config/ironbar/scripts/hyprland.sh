#!/bin/dash
# <=====================================================================>

#   ██╗  ██╗██╗   ██╗██████╗ ██████╗ ██╗      █████╗ ███╗   ██╗██████╗
#   ██║  ██║╚██╗ ██╔╝██╔══██╗██╔══██╗██║     ██╔══██╗████╗  ██║██╔══██╗
#   ███████║ ╚████╔╝ ██████╔╝██████╔╝██║     ███████║██╔██╗ ██║██║  ██║
#   ██╔══██║  ╚██╔╝  ██╔═══╝ ██╔══██╗██║     ██╔══██║██║╚██╗██║██║  ██║
#   ██║  ██║   ██║   ██║     ██║  ██║███████╗██║  ██║██║ ╚████║██████╔╝
#   ╚═╝  ╚═╝   ╚═╝   ╚═╝     ╚═╝  ╚═╝╚══════╝╚═╝  ╚═╝╚═╝  ╚═══╝╚═════╝

# <=====================================================================>
#                           @Author: TheWisker
# <=====================================================================>
#                      Hyprland IPC Observer Daemon
# <=====================================================================>
#  [Variables] Icons:
# <=====================================================================>
ICON_FLOATING='󱂬'; ICON_PINNED='󰐃'; ICON_SWALLOWING='ᗧ'
# <=====================================================================>
ICON_WKSP_DESKTOP='✹ '; ICON_WKSP_HIDDEN='❂ '; ICON_WKSP_SECRET='⚙ '
# <=====================================================================>
ICON_WKSP_PRIMARY='1 '; ICON_WKSP_SECONDARY='2 '
# <=====================================================================>
#  [Variables] PID:
# <=====================================================================>
WATCHDOG_PID=''
CURRENT_SUBMAP="$(hyprctl submap 2>/dev/null)"
[ "$CURRENT_SUBMAP" = 'default' ] && CURRENT_SUBMAP=''
printf '%s' "$CURRENT_SUBMAP" > '/dev/shm/ironbar_submap'
printf '0' > '/dev/shm/ironbar_has_pips'
ironbar var set submap "$CURRENT_SUBMAP" >/dev/null 2>&1
# <=====================================================================>
#  [Lock] Single instance enforcement:
# <=====================================================================>
exec 9>'/dev/shm/ironbar_hyprland.lock'
if ! flock -n 9; then
    exit 0
fi
# <=====================================================================>
#  [Functional] Hyprland:
# <=====================================================================>
#  Clenup watchdog process
# <=====================================================================>
cleanup() {
    trap '' INT TERM EXIT
    [ -n "$WATCHDOG_PID" ] && kill "$WATCHDOG_PID" 2>/dev/null
    for child in $(pgrep -P $$ 2>/dev/null); do
        pkill -P "$child" 2>/dev/null
        kill "$child" 2>/dev/null
    done
    rm -f '/dev/shm/ironbar_hyprland.lock'
}
# <=====================================================================>
#  [Core] Update Logic
# <=====================================================================>
update_window() {
    local aw="${1:-$(hyprctl activewindow -j 2>/dev/null)}"

    # <=================================================================>
    #  Window States (Floating, Pinned, Swallow) & Visibility
    # <=================================================================>

    local st=''
    if [ "$aw" != '{}' ] && [ -n "$aw" ]; then
        ironbar var set show_window '1' >/dev/null 2>&1
        ironbar style remove-class workspaces-custom 'ws-empty' >/dev/null 2>&1
        # Direct grep -q evaluation avoids expensive subshells
        echo "$aw" | grep -q '"floating": true' && st="${st}$ICON_FLOATING  "
        echo "$aw" | grep -q '"pinned": true' && st="${st}$ICON_PINNED "
        # In current Hyprland, a swallowing window has a non-zero hex address
        echo "$aw" | grep -E -q '"swallowing": ("0x[1-9a-fA-F]|[1-9])' && st="${st}$ICON_SWALLOWING "
    else
        ironbar var set show_window '0' >/dev/null 2>&1
        ironbar style add-class workspaces-custom 'ws-empty' >/dev/null 2>&1
    fi
    # Trim trailing space and push state
    st="${st%"${st##*[! ]}"}"
    ironbar var set win_states "$st" >/dev/null 2>&1
    if [ -n "$st" ]; then
        ironbar style add-class window-custom 'win-has-state' >/dev/null 2>&1
    else
        ironbar style remove-class window-custom 'win-has-state' >/dev/null 2>&1
    fi
}

update_layout() {
    local aw="${1:-$(hyprctl activewindow -j 2>/dev/null)}"
    local wk="$2"

    # <=================================================================>
    #  Window & Workspace Layout
    # <=================================================================>

    local ly=''
    local ws_name=''
    if [ "$aw" != '{}' ] && [ -n "$aw" ]; then
        if echo "$aw" | grep -E -q '"fullscreen": [13]'; then
            ly='max'
        elif echo "$aw" | sed -n '/"tags": \[/,/\]/p' | grep -q '"layout_float"'; then
            ly='floating'
        else
            ws_name="$(echo "$aw" | sed -n '/"workspace":/,/}/s/.*"name": "\([^"]*\)".*/\1/p')"
        fi
    fi

    if [ -z "$ly" ]; then
        local wly=''
        if [ -n "$ws_name" ]; then
            [ -z "$wk" ] && wk="$(hyprctl workspaces -j 2>/dev/null)"
            wly="$(echo "$wk" | sed -n '/"name": "'"$ws_name"'"/,/"tiledLayout"/s/.*"tiledLayout": "\([^"]*\)".*/\1/p')"
        fi
        if [ -z "$wly" ]; then
            local awsp="$(hyprctl activeworkspace -j 2>/dev/null)"
            wly="$(echo "$awsp" | sed -n 's/.*"tiledLayout": "\([^"]*\)".*/\1/p')"
            [ -z "$ws_name" ] && ws_name="$(echo "$awsp" | sed -n 's/.*"name": "\([^"]*\)".*/\1/p')"
        fi

        case "$wly" in
            dwindle)
                ly='dwindle'
            ;;
            monocle)
                ly='magnifier'
            ;;
            master)
                local ori=''
                [ -n "$ws_name" ] && ori="$(hyprctl workspacerules -j 2>/dev/null | sed -n '/"workspaceString": "'"$ws_name"'"/,/}/s/.*"orientation": "\([^"]*\)".*/\1/p')"
                [ -z "$ori" ] && ori="$(hyprctl getoption master:orientation -j 2>/dev/null | sed -n 's/.*"str": "\([^"]*\)".*/\1/p')"
                case "$ori" in
                    top|right|left|bottom) ly="master_$ori" ;;
                    *) ly='master_left' ;;
                esac
            ;;
            scrolling)
                local dir=''
                [ -n "$ws_name" ] && dir="$(hyprctl workspacerules -j 2>/dev/null | sed -n '/"workspaceString": "'"$ws_name"'"/,/}/s/.*"\(direction\|orientation\)": "\([^"]*\)".*/\2/p')"
                [ -z "$dir" ] && dir="$(hyprctl getoption scrolling:direction -j 2>/dev/null | sed -n 's/.*"str": "\([^"]*\)".*/\1/p')"
                case "$dir" in
                    up|down|vertical) ly='scroll_vertical' ;;
                    *) ly='scroll_horizontal' ;;
                esac
            ;;
        esac
    fi

    [ -n "$ly" ] && ironbar var set layout "$ly" >/dev/null 2>&1
}

update_pips() {
    local wk="${1:-$(hyprctl workspaces -j 2>/dev/null)}"
    local ws="$(hyprctl monitors -j 2>/dev/null | sed -n '/"specialWorkspace":/,/}/s/.*"name": "\(special:[^"]*\)".*/\1/p' | head -n 1)"

    # <=================================================================>
    #  Special Pips (Desktop, Hidden, Secret) & Submap Visibility
    # <=================================================================>

    local has_pips='0'
    local has_submapip='0'
    local cur_submap=''
    read -r cur_submap 2>/dev/null < '/dev/shm/ironbar_submap'
    [ -n "$cur_submap" ] && has_submapip='1'

    # Desktop workspace
    if echo "$wk" | grep -q '"name": "special:desktop"'; then
        ironbar var set pip_desktop "$ICON_WKSP_DESKTOP" >/dev/null 2>&1
        ironbar style add-class submapip-custom 'pip-dsk-active' >/dev/null 2>&1
        has_pips='1'
    else
        ironbar var set pip_desktop '' >/dev/null 2>&1
        ironbar style remove-class submapip-custom 'pip-dsk-active' >/dev/null 2>&1
    fi
    # Hidden workspace
    if [ "$ws" = 'special:hidden' ]; then
        ironbar var set pip_hidden "$ICON_WKSP_HIDDEN" >/dev/null 2>&1
        ironbar style add-class submapip-custom 'pip-hid-active' >/dev/null 2>&1
        ironbar style remove-class submapip-custom 'pip-hid-inactive' >/dev/null 2>&1
        has_pips='1'
    elif echo "$wk" | grep -q '"name": "special:hidden"'; then
        ironbar var set pip_hidden "$ICON_WKSP_HIDDEN" >/dev/null 2>&1
        ironbar style add-class submapip-custom 'pip-hid-inactive' >/dev/null 2>&1
        ironbar style remove-class submapip-custom 'pip-hid-active' >/dev/null 2>&1
        has_pips='1'
    else
        ironbar var set pip_hidden '' >/dev/null 2>&1
        ironbar style remove-class submapip-custom 'pip-hid-active' >/dev/null 2>&1
        ironbar style remove-class submapip-custom 'pip-hid-inactive' >/dev/null 2>&1
    fi
    # Secret workspace
    if [ "$ws" = 'special:secret' ]; then
        ironbar var set pip_secret "$ICON_WKSP_SECRET" >/dev/null 2>&1
        ironbar style add-class submapip-custom 'pip-sec-active' >/dev/null 2>&1
        has_pips='1'
    else
        ironbar var set pip_secret '' >/dev/null 2>&1
        ironbar style remove-class submapip-custom 'pip-sec-active' >/dev/null 2>&1
    fi
    # Primary workspace
    if [ "$ws" = 'special:primary' ]; then
        ironbar var set pip_primary "$ICON_WKSP_PRIMARY" >/dev/null 2>&1
        ironbar style add-class submapip-custom 'pip-primary-active' >/dev/null 2>&1
        ironbar style remove-class submapip-custom 'pip-primary-inactive' >/dev/null 2>&1
        has_pips='1'
    elif echo "$wk" | grep -q '"name": "special:primary"'; then
        ironbar var set pip_primary "$ICON_WKSP_PRIMARY" >/dev/null 2>&1
        ironbar style add-class submapip-custom 'pip-primary-inactive' >/dev/null 2>&1
        ironbar style remove-class submapip-custom 'pip-primary-active' >/dev/null 2>&1
        has_pips='1'
    else
        ironbar var set pip_primary '' >/dev/null 2>&1
        ironbar style remove-class submapip-custom 'pip-primary-active' >/dev/null 2>&1
        ironbar style remove-class submapip-custom 'pip-primary-inactive' >/dev/null 2>&1
    fi
    # Secondary workspace
    if [ "$ws" = 'special:secondary' ]; then
        ironbar var set pip_secondary "$ICON_WKSP_SECONDARY" >/dev/null 2>&1
        ironbar style add-class submapip-custom 'pip-secondary-active' >/dev/null 2>&1
        ironbar style remove-class submapip-custom 'pip-secondary-inactive' >/dev/null 2>&1
        has_pips='1'
    elif echo "$wk" | grep -q '"name": "special:secondary"'; then
        ironbar var set pip_secondary "$ICON_WKSP_SECONDARY" >/dev/null 2>&1
        ironbar style add-class submapip-custom 'pip-secondary-inactive' >/dev/null 2>&1
        ironbar style remove-class submapip-custom 'pip-secondary-active' >/dev/null 2>&1
        has_pips='1'
    else
        ironbar var set pip_secondary '' >/dev/null 2>&1
        ironbar style remove-class submapip-custom 'pip-secondary-active' >/dev/null 2>&1
        ironbar style remove-class submapip-custom 'pip-secondary-inactive' >/dev/null 2>&1
    fi

    printf '%s' "$has_pips" > '/dev/shm/ironbar_has_pips'
    [ "$has_pips" = '1' ] && has_submapip='1'
    ironbar var set show_submapip "$has_submapip" >/dev/null 2>&1
}

update_all() {
    local aw="$(hyprctl activewindow -j 2>/dev/null)"
    local wk="$(hyprctl workspaces -j 2>/dev/null)"
    update_window "$aw"
    update_layout "$aw" "$wk"
    update_pips "$wk"
}
# <=====================================================================>
#  [Sequential] Hyprland:
# <=====================================================================>
#  Ensure no orphans on exit
# <=====================================================================>
trap 'cleanup; exit 0' INT TERM EXIT
# <=====================================================================>
#  Start watchdog to bind lifecycle to ironbar's
# <=====================================================================>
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
# <=====================================================================>
#  Start hyprland socket listening loop
# <=====================================================================>
# Executed in background so 'wait' can catch interruptions instantly
# Dedicated fast-path listener for submap events (never blocked by window burst updates)
(
    while true; do
        socat -U - "UNIX-CONNECT:$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket2.sock" | while read -r line; do
            case "$line" in
                'submap>>'*)
                    sub="${line#*>>}"
                    printf '%s' "$sub" > '/dev/shm/ironbar_submap'
                    ironbar var set submap "$sub" >/dev/null 2>&1
                    if [ -n "$sub" ]; then
                        ironbar var set show_submapip '1' >/dev/null 2>&1
                    else
                        hp='0'
                        read -r hp 2>/dev/null < '/dev/shm/ironbar_has_pips'
                        ironbar var set show_submapip "${hp:-0}" >/dev/null 2>&1
                    fi
                ;;
            esac
        done
        sleep 1
    done
) >/dev/null 2>&1 &

(
    while true; do
        socat -U - "UNIX-CONNECT:$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket2.sock" | while read -r line; do
            case "$line" in
                'pin>>'*)
                    update_window
                ;;
                'fullscreen>>'*|'configreloaded>>'*)
                    update_layout
                ;;
                'activewindowv2>>'*|'changefloatingmode>>'*)
                    aw="$(hyprctl activewindow -j 2>/dev/null)"
                    update_window "$aw"
                    update_layout "$aw"
                ;;
                'createworkspacev2>>'*|'destroyworkspacev2>>'*)
                    update_pips
                ;;
                'activespecialv2>>'*)
                    wk="$(hyprctl workspaces -j 2>/dev/null)"
                    update_pips "$wk"
                    update_layout '' "$wk"
                ;;
                'openwindow>>'*|'closewindow>>'*|'movewindowv2>>'*|'workspacev2>>'*|'focusedmonv2>>'*)
                    update_all
                ;;
            esac
        done
        sleep 1
    done
) >/dev/null 2>&1 &
LISTENER_PID=$!
# Execute first state
sleep 3; update_all
# Wait indefinitely until all childs die
wait "$LISTENER_PID"
# <=====================================================================>