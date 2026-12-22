-- <=============================================================>

--   ██████╗  █████╗ ████████╗████████╗███████╗██████╗ ██╗   ██╗
--   ██╔══██╗██╔══██╗╚══██╔══╝╚══██╔══╝██╔════╝██╔══██╗╚██╗ ██╔╝
--   ██████╔╝███████║   ██║      ██║   █████╗  ██████╔╝ ╚████╔╝
--   ██╔══██╗██╔══██║   ██║      ██║   ██╔══╝  ██╔══██╗  ╚██╔╝
--   ██████╔╝██║  ██║   ██║      ██║   ███████╗██║  ██║   ██║
--   ╚═════╝ ╚═╝  ╚═╝   ╚═╝      ╚═╝   ╚══════╝╚═╝  ╚═╝   ╚═╝

-- <=============================================================>
--                       @Author: TheWisker
-- <=============================================================>
--                 Drainage Ironbar Render Script
-- <=============================================================>
--  [Imports] Lua:
-- <=============================================================>
local io_open             = io.open
local math_max            = math.max
local math_min            = math.min
local tonumber            = tonumber
local pcall               = pcall
local ipairs              = ipairs
-- <=============================================================>
--  [Variables] Hardware Configuration:
-- <=============================================================>
--  Define the maximum expected wattage
--  Sets the 100% threshold for max speed and full color
-- <=============================================================>
local MAX_WATTS_RANGE     = 65.0
-- <=============================================================>
--  Define animation speed boundaries
-- <=============================================================>
local MIN_ANIMATION_SPEED = 0.15 -- Speed at near 0W
local MAX_ANIMATION_SPEED = 0.70 -- Speed at MAX_WATTS_RANGE or above
-- <=============================================================>
--  [Variables] State:
-- <=============================================================>
local colors_loaded       = false
local bat_path            = nil
local bat_detected        = false
local cached_status       = "Discharging"
local cached_watts        = 10.0
local frame_count         = 0
local current_anim_offset = 0.0
local smooth_speed        = MIN_ANIMATION_SPEED
-- <=============================================================>
local color_active, color_inactive, color_error
-- <=============================================================>
--  [Variables] Pre-allocated Memory (Zero-GC):
-- <=============================================================>
local smooth_color        = { 0.5, 0.5, 0.5, 1.0 }
local try_paths           = { "/sys/class/power_supply/BAT0", "/sys/class/power_supply/BAT1" }
-- <=============================================================>
--  [Functions] Battery:
-- <=============================================================>
--  Detect battery path
-- <=============================================================>
local function detect_battery()
    for _, path in ipairs(try_paths) do
        local f = io_open(path .. "/status", "r")
        if f then
            f:close()
            bat_path = path
            bat_detected = true
            return
        end
    end
    bat_detected = false
end
-- <=============================================================>
--  Read wattage and status cleanly
-- <=============================================================>
local function update_power_metrics()
    if not bat_detected then return end

    local sf = io_open(bat_path .. "/status", "r")
    if sf then
        local raw_status = sf:read("*l") or "Discharging"
        sf:close()
        if raw_status == "Charging" or raw_status == "Full" then
            cached_status = raw_status
        else
            cached_status = "Discharging"
        end
    end

    local watts = 0.0
    local pf = io_open(bat_path .. "/power_now", "r")
    if pf then
        local raw_val = tonumber(pf:read("*l")) or 0
        pf:close()
        watts = raw_val * 1e-6
    else
        local cf = io_open(bat_path .. "/current_now", "r")
        if cf then
            local raw_val = tonumber(cf:read("*l")) or 0
            cf:close()

            local vf = io_open(bat_path .. "/voltage_now", "r")
            local volt = 12000000
            if vf then
                volt = tonumber(vf:read("*l")) or 12000000
                vf:close()
            end
            watts = (raw_val * volt) * 1e-12
        end
    end

    -- Clamp minimum to 1.0, to guarantee valid number
    -- Clams maximum to MAX_WATTS_RANGE, to guarantee valid number
    cached_watts = math_max(1.0, math_min(MAX_WATTS_RANGE, watts))
end
-- <=============================================================>
--  Pre-allocated render target color (zero-GC)
-- <=============================================================>
local target_color = { 0.5, 0.5, 0.5, 1.0 }
-- <=============================================================>
--  [Sequential] Battery:
-- <=============================================================>
--  Render Loop
-- <=============================================================>
return function(cr, width, height)
    if not colors_loaded then
        detect_battery()
        update_power_metrics()

        local ok, c = pcall(dofile, ironbar.config_dir .. "/scripts/colors.lua")
        if ok and c then
            color_active   = c.primary or { 0.4, 0.8, 1.0, 1.0 }
            color_inactive = c.secondary or { 0.6, 0.6, 0.6, 1.0 }
            color_error    = c.error or { 1.0, 0.3, 0.3, 1.0 }
        else
            color_active   = { 0.4, 0.8, 1.0, 1.0 }
            color_inactive = { 0.6, 0.6, 0.6, 1.0 }
            color_error    = { 1.0, 0.4, 0.3, 1.0 }
        end
        colors_loaded = true
    end

    frame_count = frame_count + 1
    if frame_count >= 50 then
        update_power_metrics()
        frame_count = 0
    end

    local target_speed = 0.0

    -- Normalize usage from 0.0 to 1.0 based on MAX_WATTS_RANGE ceiling
    local usage_ratio = cached_watts / MAX_WATTS_RANGE
    local speed_range = MAX_ANIMATION_SPEED - MIN_ANIMATION_SPEED

    if cached_status == "Discharging" then
        -- Y grows downwards. Positive speed = Downwards cascade (Drainage)
        target_speed = MIN_ANIMATION_SPEED + (usage_ratio * speed_range)

        -- Solid RGB interpolation from Inactive to Error color
        target_color[1] = color_inactive[1] + ((color_error[1] - color_inactive[1]) * usage_ratio)
        target_color[2] = color_inactive[2] + ((color_error[2] - color_inactive[2]) * usage_ratio)
        target_color[3] = color_inactive[3] + ((color_error[3] - color_inactive[3]) * usage_ratio)
        target_color[4] = 1.0
    elseif cached_status == "Charging" then
        -- Negative speed = Upwards cascade (Charging)
        target_speed = -(MIN_ANIMATION_SPEED + (usage_ratio * speed_range))
        target_color[1] = color_active[1]
        target_color[2] = color_active[2]
        target_color[3] = color_active[3]
        target_color[4] = 1.0
    else
        -- Full (Static or extremely slow baseline)
        target_speed = 0.0
        target_color[1] = color_inactive[1]
        target_color[2] = color_inactive[2]
        target_color[3] = color_inactive[3]
        target_color[4] = 1.0
    end

    -- Smooth interpolations to prevent visual jumping
    smooth_speed = (smooth_speed * 0.95) + (target_speed * 0.05)
    smooth_color[1] = (smooth_color[1] * 0.9) + (target_color[1] * 0.1)
    smooth_color[2] = (smooth_color[2] * 0.9) + (target_color[2] * 0.1)
    smooth_color[3] = (smooth_color[3] * 0.9) + (target_color[3] * 0.1)

    -- Update the continuous animation phase
    current_anim_offset = (current_anim_offset + smooth_speed) % 10.0

    -- <=============================================================>
    --  [Render] Draw Chevrons
    -- <=============================================================>
    cr:save()
    cr:rectangle(0, 0, width, height)
    cr:clip()

    cr:set_line_width(2.0)
    cr:set_line_cap(CAIRO_LINE_CAP_ROUND)
    cr:set_line_join(CAIRO_LINE_JOIN_ROUND)

    for i = -1, 5 do
        local y_pos = (i * 10.0) + current_anim_offset

        local edge_fade = 1.0
        if y_pos < 10.0 then
            edge_fade = math_max(0.0, y_pos * 0.1)
        elseif y_pos > 32.0 then
            edge_fade = math_max(0.0, (height - y_pos) * 0.1)
        end

        cr:set_source_rgba(
            smooth_color[1],
            smooth_color[2],
            smooth_color[3],
            edge_fade
        )

        -- Orientation depends on state, independent of math direction
        if cached_status == "Discharging" then
            cr:move_to(3, y_pos - 3)
            cr:line_to(10, y_pos + 1)
            cr:line_to(17, y_pos - 3)
        else
            cr:move_to(3, y_pos + 3)
            cr:line_to(10, y_pos - 1)
            cr:line_to(17, y_pos + 3)
        end
        cr:stroke()
    end

    cr:restore()
end
-- <=============================================================>
