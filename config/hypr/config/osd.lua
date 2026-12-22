-- ===========================>

--   ██████╗ ███████╗██████╗
--  ██╔═══██╗██╔════╝██╔══██╗
--  ██║   ██║███████╗██║  ██║
--  ██║   ██║╚════██║██║  ██║
--  ╚██████╔╝███████║██████╔╝
--   ╚═════╝ ╚══════╝╚═════╝

-- ===========================>
-- ==== @author TheWisker ====>
-- https://github.com/TheWisker
-- ===========================>
--  [Imports] Lua:
-- ===========================>
local format = string.format
local timer = hl.timer
-- ===========================>
--  [Imports] Hyprland:
-- ===========================>
local exec = hl.dsp.exec_cmd
local dispatch = hl.dispatch
-- ===========================>
--  [Variables] Config:
-- ===========================>
-- Time in seconds to show OSD
-- ===========================>
local OSD_TIMEOUT = 2
-- ===========================>
--  [Module] Table:
-- ===========================>
local this = {}
-- ===========================>
--  [Functions] OSD:
-- ===========================>
--  Timer & concurrency tracker
-- ===========================>
local hide_timer = nil
local hide_seq = 0
-- ===========================>
local function trigger_osd(updates)
    hide_seq = hide_seq + 1
    local seq = hide_seq
    if hide_timer then
        hide_timer:stop()
        hide_timer = nil
    end
    local template = [[sh -c '
        %s
        ironbar bar osd-bar show >/dev/null 2>&1
    ']]
    dispatch(exec(format(template, updates)))
    hide_timer = timer(function()
        if seq ~= hide_seq then return end
        hide_timer = nil
        dispatch(exec([[sh -c '
            ironbar bar osd-bar hide >/dev/null 2>&1
            ironbar var set show_osd_message 0 >/dev/null 2>&1
            ironbar var set show_osd_volume 0 >/dev/null 2>&1
            ironbar var set show_osd_caps 0 >/dev/null 2>&1
            ironbar var set show_osd_num 0 >/dev/null 2>&1
        ']]))
    end, { timeout = OSD_TIMEOUT * 1000, type = 'oneshot' })
end
-- ===========================>
-- [Functions] OSD:
-- ===========================>
--  Generic Message
-- ===========================>
function this.message(msg)
    local updates = format([[
        ironbar var set osd_message "%s" >/dev/null 2>&1
        ironbar var set show_osd_message 1 >/dev/null 2>&1
    ]], msg)
    return trigger_osd(updates)
end
-- ===========================>
--  Volume Indicator
-- ===========================>
function this.volume()
    local updates = [[
        sink="$(pactl get-default-sink 2>/dev/null)"
        vol="$(pactl get-sink-volume "$sink" 2>/dev/null | head -n1 | awk "{print \$5}" | tr -d "%")"
        if pactl get-sink-mute "$sink" 2>/dev/null | grep -q "yes"; then
            icon="󰝟"
        else
            icon="󰕾"
        fi
        ironbar var set osd_volume_icon "$icon" >/dev/null 2>&1
        ironbar var set osd_volume_value "$vol" >/dev/null 2>&1
        ironbar var set show_osd_volume 1 >/dev/null 2>&1
    ]]
    return trigger_osd(updates)
end
-- ===========================>
--  Capslock Indicator
-- ===========================>
function this.capslock()
    local updates = [[
        sleep 0.05
        st="$(cat /sys/class/leds/*capslock/brightness 2>/dev/null | head -n1)"
        [ "$st" = "1" ] && val="ON" || val="OFF"
        ironbar var set osd_caps_value "$val" >/dev/null 2>&1
        ironbar var set show_osd_caps 1 >/dev/null 2>&1
    ]]
    return trigger_osd(updates)
end
-- ===========================>
--  Numlock Indicator
-- ===========================>
function this.numlock()
    local updates = [[
        sleep 0.05
        st="$(cat /sys/class/leds/*numlock/brightness 2>/dev/null | head -n1)"
        [ "$st" = "1" ] && val="ON" || val="OFF"
        ironbar var set osd_num_value "$val" >/dev/null 2>&1
        ironbar var set show_osd_num 1 >/dev/null 2>&1
    ]]
    return trigger_osd(updates)
end
-- ===========================>
return this
-- ===========================>
