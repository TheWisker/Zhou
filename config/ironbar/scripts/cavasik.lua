-- <======================================================>

--    ██████╗ █████╗ ██╗   ██╗ █████╗ ███████╗██╗██╗  ██╗
--   ██╔════╝██╔══██╗██║   ██║██╔══██╗██╔════╝██║██║ ██╔╝
--   ██║     ███████║██║   ██║███████║███████╗██║█████╔╝
--   ██║     ██╔══██║╚██╗ ██╔╝██╔══██║╚════██║██║██╔═██╗
--   ╚██████╗██║  ██║ ╚████╔╝ ██║  ██║███████║██║██║  ██╗
--    ╚═════╝╚═╝  ╚═╝  ╚═══╝  ╚═╝  ╚═╝╚══════╝╚═╝╚═╝  ╚═╝

-- <======================================================>
--                   @Author: TheWisker
-- <======================================================>
--              Cavasik Ironbar Render Script
-- <======================================================>
--  [Imports] Lua:
-- <======================================================>
local io_open                 = io.open
local string_find             = string.find
local string_sub              = string.sub
local tonumber                = tonumber
local math_max                = math.max
local math_min                = math.min
local pcall                   = pcall
-- <======================================================>
--  [Variables] State:
-- <======================================================>
local EXPECTED_BARS           = 36
local prev_bars               = {}
local raw_bars                = {}
local top_points              = {}
local bot_points              = {}
-- <======================================================>
local current_visual_progress = 0
local colors_loaded           = false
-- <======================================================>
local color_active, color_inactive
-- <======================================================>
local CAVA_FIFO_PATH          = "/dev/shm/ironbar_cava"
local MEDIA_CHECK_EVERY       = 30
-- <======================================================>
local fifo_handle             = nil
local media_active            = false
local media_active_known      = false
local render_frame            = 0
-- <======================================================>
--  [Variables] Pre-allocated Memory (Zero-GC):
-- <======================================================>
--  Preallocate tables to avoid GC
-- <======================================================>
for i = 1, EXPECTED_BARS do
    prev_bars[i]  = 0
    raw_bars[i]   = 0
    top_points[i] = { x = 0, y = 0 }
    bot_points[i] = { x = 0, y = 0 }
end
-- <======================================================>
--  [Functions] Cavasik:
-- <======================================================>
--  Non-blocking FIFO open:
-- <======================================================>
local function open_cava_reader()
    local probe = io_open(CAVA_FIFO_PATH, "r+")
    if not probe then return nil end
    local reader = io_open(CAVA_FIFO_PATH, "r")
    probe:close()
    return reader
end
-- <======================================================>
--  Fast pattern-less string parser for raw Cava output
-- <======================================================>
local function parse_cava_line(line)
    local i = 1
    local pos = 1
    local len = #line
    while i <= EXPECTED_BARS do
        -- Plain text search (true flag) is much faster than regex
        local sep = string_find(line, ";", pos, true)
        if not sep then sep = len + 1 end
        -- Check if we on first or last bar
        if (i == 1) or (i == EXPECTED_BARS) then
            raw_bars[i] = 0
        else
            if (sep == pos) then
                raw_bars[i] = 0
            else
                raw_bars[i] = tonumber(string_sub(line, pos, sep - 1)) or 0
            end
        end
        pos = sep + 1
        i = i + 1
        if (pos > len) then break end
    end
end
-- <======================================================>
--  [Sequential] Cavasik:
-- <======================================================>
--  Render Loop
-- <======================================================>
return function(cr, width, height)
    -- Load colors once dynamically
    if not colors_loaded then
        local ok, c = pcall(dofile, ironbar.config_dir .. "/scripts/colors.lua")
        if ok and c then
            color_active   = c.primary or { 0.4, 0.8, 1.0, 1.0 }
            color_inactive = c.tertiary or { 0.6, 0.6, 0.6, 1.0 }
        else
            color_active   = { 0.4, 0.8, 1.0, 1.0 }
            color_inactive = { 0.6, 0.6, 0.6, 1.0 }
        end
        colors_loaded = true
    end
    -- Poll media_active ironvar before doing any per-frame easing
    render_frame = render_frame + 1
    if (not media_active_known) or (render_frame % MEDIA_CHECK_EVERY == 0) then
        local ma = ironbar:var_get("media_active")
        media_active = not (ma == 0 or ma == "0" or ma == false)
        media_active_known = true
        if not media_active and fifo_handle then
            fifo_handle:close()
            fifo_handle = nil
        end
    end
    -- Ancestor is hidden by show_if in this state so skip the whole draw
    if not media_active then return end
    -- Smooth easing for progress bar (mult is faster than div)
    local percent_str = ironbar:var_get("media_percent")
    local target_percent = tonumber(percent_str) or 0
    current_visual_progress = (current_visual_progress * 0.85) + (target_percent * 0.15)
    local split_ratio = math_max(0, math_min(1, current_visual_progress * 0.01))
    --  Persistent FIFO handle (non-blocking open, non-blocking EOF)
    if not fifo_handle then
        fifo_handle = open_cava_reader()
    end
    if fifo_handle then
        local line = fifo_handle:read("*l")
        if line then
            if line ~= "" then parse_cava_line(line) end
        else
            -- EOF = cava is gone. Close, retry next frame (still non-blocking).
            fifo_handle:close()
            fifo_handle = nil
        end
    else
        -- FIFO unlinked: decay bars smoothly toward silence.
        for i = 1, EXPECTED_BARS do raw_bars[i] = 0 end
    end
    -- Mathematical constants for geometry
    local bar_width = (width - 4) / (EXPECTED_BARS - 1)
    local half_bar_width = bar_width * 0.5
    local half_height = height * 0.5
    -- Path Geometry Pre-calculation
    cr:save()
    for i = 1, EXPECTED_BARS do
        -- Temporal interpolation for smooth animations
        prev_bars[i] = (prev_bars[i] * 0.7) + (raw_bars[i] * 0.3)
        -- Enforce minimum bar height
        local bar_h = math_max(2, (prev_bars[i] * 0.001) * half_height)
        local x_pos = 2 + (i - 1) * bar_width
        -- Update pre-allocated memory
        top_points[i].x = x_pos
        top_points[i].y = half_height - bar_h
        bot_points[i].x = x_pos
        bot_points[i].y = half_height + bar_h
    end
    -- <======================================================>
    --  [Render] Inverted Mirror Wave
    -- <======================================================>
    cr:move_to(0, half_height)
    cr:curve_to(0, top_points[1].y, 1, top_points[1].y, 2, top_points[1].y)
    for i = 1, EXPECTED_BARS - 1 do
        local p1 = top_points[i]
        local p2 = top_points[i + 1]
        local cp1_x = p1.x + half_bar_width
        cr:curve_to(cp1_x, p1.y, cp1_x, p2.y, p2.x, p2.y)
    end
    cr:curve_to(width - 1, top_points[EXPECTED_BARS].y, width, top_points[EXPECTED_BARS].y, width, half_height)
    cr:close_path()
    -- <======================================================>
    --  [Render] Normal Wave
    -- <======================================================>
    cr:move_to(0, half_height)
    cr:curve_to(0, bot_points[1].y, 1, bot_points[1].y, 2, bot_points[1].y)
    for i = 1, EXPECTED_BARS - 1 do
        local p1 = bot_points[i]
        local p2 = bot_points[i + 1]
        local cp1_x = p1.x + half_bar_width
        cr:curve_to(cp1_x, p1.y, cp1_x, p2.y, p2.x, p2.y)
    end
    cr:curve_to(width - 1, bot_points[EXPECTED_BARS].y, width, bot_points[EXPECTED_BARS].y, width, half_height)
    cr:close_path()
    -- Send complex geometry to GPU
    cr:clip()
    -- <======================================================>
    --  [Render] Fill Colors (Played vs Remaining)
    -- <======================================================>
    local split_pixel = width * split_ratio
    -- Left Block (Played Progress - Primary Color)
    cr:set_source_rgba(color_active[1], color_active[2], color_active[3], color_active[4] or 1.0)
    cr:rectangle(0, 0, split_pixel, height)
    cr:fill()
    -- Right Block (Remaining Progress - Secondary Color)
    cr:set_source_rgba(color_inactive[1], color_inactive[2], color_inactive[3], color_inactive[4] or 1.0)
    cr:rectangle(split_pixel, 0, width, height)
    cr:fill()
    cr:restore()
end
-- <======================================================>
