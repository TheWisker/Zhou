-- =================================================================>

--   ██╗  ██╗███████╗██╗   ██╗██████╗ ██╗███╗   ██╗██████╗ ███████╗
--   ██║ ██╔╝██╔════╝╚██╗ ██╔╝██╔══██╗██║████╗  ██║██╔══██╗██╔════╝
--   █████╔╝ █████╗   ╚████╔╝ ██████╔╝██║██╔██╗ ██║██║  ██║███████╗
--   ██╔═██╗ ██╔══╝    ╚██╔╝  ██╔══██╗██║██║╚██╗██║██║  ██║╚════██║
--   ██║  ██╗███████╗   ██║   ██████╔╝██║██║ ╚████║██████╔╝███████║
--   ╚═╝  ╚═╝╚══════╝   ╚═╝   ╚═════╝ ╚═╝╚═╝  ╚═══╝╚═════╝ ╚══════╝

-- =================================================================>
-- ======================= @author TheWisker =======================>
-- ================== https://github.com/TheWisker =================>
-- =================================================================>
--  [Imports] Lua:
-- =================================================================>
local floor = math.floor
local format = string.format
-- =================================================================>
--  [Imports] Hyprland:
-- =================================================================>
local on = hl.on
local bind = hl.bind
local timer = hl.timer
local config = hl.config
local dispatch = hl.dispatch
local window_rule = hl.window_rule
local define_submap = hl.define_submap
local workspace_rule = hl.workspace_rule
-- =================================================================>
local group = hl.dsp.group
local cursor = hl.dsp.cursor
local layout = hl.dsp.layout
local window = hl.dsp.window
local workspace = hl.dsp.workspace
-- =================================================================>
local focus = hl.dsp.focus
local exec = hl.dsp.exec_cmd
local submap = hl.dsp.submap
local reload_config = hl.dsp.reload_config
local reload_renderer = hl.dsp.force_renderer_reload
-- =================================================================>
local get_config = hl.get_config
local get_window = hl.get_window
local get_windows = hl.get_windows
local get_monitors = hl.get_monitors
local get_workspace = hl.get_workspace
local get_cursor_pos = hl.get_cursor_pos
local get_active_window = hl.get_active_window
local get_active_monitor = hl.get_active_monitor
local get_active_workspace = hl.get_active_workspace
-- =================================================================>
--  [Imports] Plugins:
-- =================================================================>
local hs = require('plugins.hyprsplit')
-- =================================================================>
local wkfocus = hs.dsp.focus
local move = hs.dsp.window.move
-- =================================================================>
--  [Imports] Modules:
-- =================================================================>
local osd = require('config.osd')
local gears = require('config.gears')
local wallpaper = require('config.wallpaper')
-- =================================================================>
--  [Variables] Modkey & Apps & Actions:
-- =================================================================>
local mod = 'SUPER'
-- =================================================================>
local apps = {
  terminal = 'kitty',
  code_editor = 'code',
  web_browser = 'firefox',
  file_manager = 'thunar',
  calculator = 'qalculate-gtk',
  music_player = 'g4music',
  game_launcher = 'cartridges',
  audio_manager = 'pavucontrol',
  clipboard_manager = 'copyq show',
  network_manager = 'kitty -o confirm_os_window_close=0 --class impala --title impala -e impala',
  system_monitor = 'kitty -o confirm_os_window_close=0 -e btop',
  bluetooth_manager = 'blueman-manager',
  color_picker = 'hyprpicker -a -n -f hex -q',
  launcher = 'rofi -modes drun,window,rofipass,filebrowser,run -show drun'
}
-- =================================================================>
local actions = {
  states = {
    nightlight = '~/.config/ironbar/scripts/raven.sh hyprsunset toggle',
    caffeine = '~/.config/ironbar/scripts/raven.sh caffine toggle',
    dnd = '~/.config/ironbar/scripts/raven.sh dunst toggle'
  },
  brightness = {
    up = '',
    down = ''
  },
  desktop = {
    session_popup = {
      show = 'ironbar bar pm-bar show',
      hide = 'ironbar bar pm-bar hide'
    },
    toggle_statusbar = 'ironbar bar pc-bar-main toggle-visible; ironbar bar pc-bar-sub toggle-visible; ironbar bar laptop-bar toggle-visible'
  },
  session = {
    restart = 'systemctl reboot',
    suspend = 'systemctl suspend',
    shutdown = 'systemctl poweroff',
    lock = 'hyprlock -q',
    exit = 'hyprctl dispatch "hl.dsp.exit()"',
    hibernate = 'systemctl hibernate'
  },
  screenshot = {
    active_monitor = 'grim -o "%s" - | satty --filename - --fullscreen --initial-tool crop',
    area_selection = 'grim -g "$(slurp)" - | satty --filename - --fullscreen --initial-tool crop'
  },
  audio = {
    pause = 'playerctl play-pause',
    next_track = 'playerctl next',
    previous_track = 'playerctl previous',
    position_up = 'playerctl position 5+',
    position_down = 'playerctl position 5-',
    mute = 'pactl set-sink-mute "$(pactl get-default-sink)" toggle',
    volume_up = 'pactl set-sink-volume "$(pactl get-default-sink)" +2%',
    volume_down = 'pactl set-sink-volume "$(pactl get-default-sink)" -2%'
  }
}
-- =================================================================>
--  [Variables] Arrows & Workspaces & Caches:
-- =================================================================>
local arrows = { 'up', 'left', 'right', 'down' }
-- =================================================================>
local workspaces = tonumber(hs.get_config('num_workspaces')) or 10
-- =================================================================>
local shader_path = os.getenv('HOME') .. '/.config/hypr/shaders/'
-- =================================================================>
local ws_float_rules = {}
-- =================================================================>
local power_state = 0
local config_cache = {}
-- =================================================================>
local gaps_cache = {}
local gaps_active = true
-- =================================================================>
local link_timer = nil
local linked_workspaces = {}
local link_event_listener = nil
-- =================================================================>
local pull_event_listener = nil
-- =================================================================>
local magnifier_active = false
-- =================================================================>
--  [Events] Auxiliar Factories:
-- =================================================================>
local function get_pull_listener()
  return on('window.active', function(w)
    if not w then return end
    -- Get pulled window
    local pw = get_window('tag:pulled')
    if not pw then return end
    -- Check if pulled window is different from active
    if (w.address == pw.address) then return end
    -- Check if there is a pulled window
    if pw.tags then
      for _, t in ipairs(pw.tags) do
        if t:match('^pullorig_') then
          local orig_ws = t:sub(10)
          -- Send it back to its original workspace
          dispatch(window.move({ window = 'address:' .. pw.address, workspace = orig_ws, follow = false }))
          -- Remove tracking tags
          dispatch(window.tag({ window = 'address:' .. pw.address, tag = '-pulled' }))
          dispatch(window.tag({ window = 'address:' .. pw.address, tag = '-' .. t }))
          break
        end
      end
    end
    -- Always self-destruct
    if pull_event_listener then
      pull_event_listener:remove()
      pull_event_listener = nil
    end
  end)
end
-- =================================================================>
local function get_link_listener()
  return on('workspace.active', function(ws)
    -- Cancel existing timer immediately on ANY workspace change
    if link_timer then
      link_timer:set_enabled(false)
      link_timer = nil
    end
    -- Self-destruct if no linked workspaces remain
    if (next(linked_workspaces) == nil) then
      if link_event_listener then
        link_event_listener:remove()
        link_event_listener = nil
      end
      return
    end
    -- Check if we got current workspace
    if not ws then return end
    -- Get target linked workspace
    local target_ws = linked_workspaces[ws.name]
    -- Start timer only if the newly focused workspace is linked
    if target_ws then
      -- Set timer
      link_timer = timer(function()
        local current_ws = get_active_workspace()
        -- Final safety check before executing the move
        if current_ws and (current_ws.name == ws.name) then
          dispatch(focus({ workspace = target_ws }))
          dispatch(focus({ workspace = current_ws }))
        end
        -- Clean up timer object
        if link_timer then
          link_timer:set_enabled(false)
          link_timer = nil
        end
      end, { timeout = 1500, type = 'oneshot' })
      -- Ensure its enabled
      link_timer:set_enabled(true)
    end
  end)
end
-- =================================================================>
--  [Functions] Keybinds Helpers:
-- =================================================================>
--  Syntactic Sugar Wrapper
-- =================================================================>
local function dsp(action)
  return function()
    dispatch(action)
  end
end
-- =================================================================>
--  Short-Long Bind
-- =================================================================>
local function bind_dual(combo, short_fn, short_desc, long_fn, long_desc, short_opts, long_opts)
  local executed_long = false
  -- Fallback to empty tables if no optional arguments are provided
  short_opts = short_opts or {}
  long_opts = long_opts or {}
  -- Inject the mandatory parameters into the options tables
  short_opts.description = short_desc
  short_opts.release = true
  long_opts.description = long_desc
  long_opts.long_press = true
  -- Consume the initial press
  bind(combo, function() end)
  -- Execute short press action
  bind(combo, function()
    if not executed_long then
      short_fn()
    end
    executed_long = false
  end, short_opts)
  -- Execute long press action
  bind(combo, function()
    executed_long = true
    long_fn()
  end, long_opts)
end
-- =================================================================>
--  General Stasher
-- =================================================================>
local function unstash_all(name)
  -- Get our special workspace
  local wksp = get_workspace('special:' .. name)
  -- Only restore if our special workspace actually has windows
  if wksp and (wksp.windows > 0) then
    local wksp_windows = get_windows({ workspace = 'special:' .. name })
    for _, w in ipairs(wksp_windows) do
      local target = 'e+0'
      if w.tags then
        for _, t in ipairs(w.tags) do
          if t:match('^' .. name .. 'orig_') then
            target = t:sub(6 + #name)
            dispatch(window.tag({ window = 'address:' .. w.address, tag = '-' .. t }))
            break
          end
        end
      end
      dispatch(
        window.move({ window = 'address:' .. w.address, workspace = target, follow = false })
      )
    end
  end
end
-- =================================================================>
local function toggle_stash_all(name)
  -- Get our special workspace
  local wksp = get_workspace('special:' .. name)
  -- Check if our special workspace has windows
  if wksp and (wksp.windows > 0) then
    unstash_all(name)
  else
    -- Loop through all windows
    for _, w in ipairs(get_windows()) do
      -- Avoid windows in special workspaces
      if not w.workspace.name:match('^special:') then
        -- Add origin tag to window
        dispatch(window.tag({ window = 'address:' .. w.address, tag = '+' .. name .. 'orig_' .. w.workspace.name }))
        -- Dispatch move to our special workspace
        dispatch(
          window.move({ window = 'address:' .. w.address, workspace = 'special:' .. name, follow = false })
        )
      end
    end
  end
end
-- =================================================================>
--  [Binds] Local Mouse (Clients):
-- =================================================================>
--  Auxiliar Function
-- =================================================================>
local function focus_monitor_relative(step)
  -- Get active monitors
  local monitors = get_monitors()
  -- Only take action if we have multiple monitors
  if (#monitors < 2) then return end
  -- Find currently focused monitor index
  local current_idx = 1
  for ix, m in ipairs(monitors) do
    if m.focused then
      current_idx = ix
      break
    end
  end
  -- Get current monitor
  local mn = monitors[current_idx]
  -- Calculate target monitor index with wrap-around
  local target_idx = (current_idx + step)
  if (target_idx > #monitors) then
    target_idx = 1
  elseif (target_idx < 1) then
    target_idx = #monitors
  end
  -- Get target monitor
  local tmn = monitors[target_idx]
  -- Get absolute cursor coordinates
  local coords = get_cursor_pos()
  -- Proceed if cursor data is valid
  if coords and (coords.x and coords.y) then
    -- Calculate proportional vector in current monitor
    local rel_x = ((coords.x - mn.x) / mn.width)
    local rel_y = ((coords.y - mn.y) / mn.height)
    -- Project proportional vector onto absolute geometry of target monitor
    local target_x = (tmn.x + (rel_x * tmn.width))
    local target_y = (tmn.y + (rel_y * tmn.height))
    -- Move cursor natively
    dispatch(cursor.move({ x = floor(target_x), y = floor(target_y) }))
  end
end
-- =================================================================>
--  Drag & Resize
-- =================================================================>
bind(mod .. ' + mouse:272', window.drag(), { mouse = true })   -- Left click
bind(mod .. ' + mouse:273', window.resize(), { mouse = true }) -- Right click
bind(mod .. ' + ALT + mouse:273', window.resize({ keep_aspect_ratio = true }), { mouse = true })
-- =================================================================>
--  Close Gracefully & Forcefully
-- =================================================================>
bind_dual(
  mod .. ' + mouse:274',
  dsp(window.close()), 'Close clicked window gracefully',
  dsp(window.kill()), 'Close clicked window forcefully'
)
-- =================================================================>
--  Focus Next/Previous Workspaces & Monitors
-- =================================================================>
bind(mod .. ' + mouse_up', wkfocus({ workspace = 'r+1' }), { description = 'Focus next workspace' })
bind(mod .. ' + mouse_down', wkfocus({ workspace = 'r-1' }), { description = 'Focus previous workspace' })
-- =================================================================>
bind(mod .. ' + ALT + mouse_up', focus({ monitor = '+1' }), { description = 'Focus next monitor' })
bind(mod .. ' + ALT + mouse_down', focus({ monitor = '-1' }), { description = 'Focus previous monitor' })
-- =================================================================>
--  Cycle Through Groups
-- =================================================================>
bind(mod .. ' + mouse:275', group.prev(), { description = 'Switch to previous window in group' }) -- Extra click 1
bind(mod .. ' + mouse:276', group.next(), { description = 'Switch to next window in group' })     -- Extra click 2
-- =================================================================>
--  Teleport Cursor to Monitor
-- =================================================================>
bind(mod .. ' + ALT + mouse:275', function() focus_monitor_relative(-1) end, { description = 'Focus previous monitor and preserve relative cursor position' }) -- Extra click 1
bind(mod .. ' + ALT + mouse:276', function() focus_monitor_relative(1) end, { description = 'Focus next monitor and preserve relative cursor position' })      -- Extra click 2
-- =================================================================>
--  [Binds] Local Keyboard (Clients):
-- =================================================================>
--  Close Gracefully & Forcefully
-- =================================================================>
bind_dual(
  mod .. ' + Q',
  dsp(window.close()), 'Close focused window gracefully',
  dsp(window.kill()), 'Close focused window forcefully'
)
-- =================================================================>
--  Minimize & Hide
-- =================================================================>
bind_dual(
  mod .. ' + CTRL + H',
  function()
    -- Get currently active window if any
    local w = get_active_window()
    if not w then return end
    -- Check if in our special workspace
    if w.workspace.name == 'special:hidden' then
      dispatch(window.move({ workspace = 'm+0', follow = false }))            -- Send to current workspace
    else
      dispatch(window.move({ workspace = 'special:hidden', follow = false })) -- Send to special workspace
    end
  end, 'Toggle minimize focused window',
  function()
    -- Get currently active window if any
    local w = get_active_window()
    if not w then return end
    -- Check if in our special workspace
    local privacy_tag = shader_path .. 'privacy.glsl'
    if w.workspace.name == 'special:secret' then
      dispatch(window.tag({ window = 'address:' .. w.address, tag = '-shader:' .. privacy_tag }))
      dispatch(window.move({ workspace = 'm+0', follow = false }))            -- Send to current workspace
    else
      dispatch(window.tag({ window = 'address:' .. w.address, tag = '+shader:' .. privacy_tag }))
      dispatch(window.move({ workspace = 'special:secret', follow = false })) -- Send to special workspace
    end
  end, 'Toggle hide focused window secretly'
)
-- =================================================================>
--  Maximize & Fullscreen
-- =================================================================>
bind_dual(
  mod .. ' + CTRL + M',
  dsp(window.fullscreen({ mode = 'maximized' })), 'Toggle maximized layout state for focused window',
  dsp(window.fullscreen_state({ action = 'toggle', internal = 0, client = 2 })), 'Toggle client fake fullscreen state for focused window'
)
-- =================================================================>
bind_dual(
  mod .. ' + CTRL + F',
  dsp(window.fullscreen_state({ action = 'toggle', internal = 2, client = 2 })), 'Toggle true fullscreen state for focused window',
  dsp(window.fullscreen_state({ action = 'toggle', internal = 2, client = 0 })), 'Toggle structural fullscreen state for focused window'
)
-- =================================================================>
--  Toggle Float
-- =================================================================>
bind_dual(
  mod .. ' + Space',
  dsp(window.float({ action = 'toggle' })), 'Toggle floating state for focused window',
  function()
    dispatch(window.float({ action = 'on' }))
    dispatch(window.pin({ action = 'on' }))
  end, 'Float and pin window'
)
-- =================================================================>
--  Toggle Sticky/Pseudotiling
-- =================================================================>
bind(mod .. ' + CTRL + P', function()
  -- Get currently active window if any
  local w = get_active_window()
  if not w then return end
  -- Switch on floating state
  if w.floating then
    dispatch(window.pin({ action = 'toggle' }))
  else
    dispatch(window.pseudo())
  end
end, { description = 'Toggle pinned/pseudotiling state for focused window' })
-- =================================================================>
--  Move to Center
-- =================================================================>
bind(mod .. ' + CTRL + C', window.center(), { description = 'Center focused window' })
-- =================================================================>
--  Toggle Shaders (Paper & Invert)
-- =================================================================>
bind_dual(
  mod .. ' + ALT + I',
  function()
    -- Define the shader to apply
    local shader = shader_path .. 'paper.glsl'
    -- Use plugin dispatcher
    hl.plugin.HyprWindowShade.togglewindowshader(shader)
    osd.message('Shader: Paper Toggled')
  end, 'Toggle paper shader on focused window',
  function()
    -- Define the shader to apply
    local shader = shader_path .. 'invert.glsl'
    -- Use plugin dispatcher
    hl.plugin.HyprWindowShade.togglewindowshader(shader)
    osd.message('Shader: Invert Toggled')
  end, 'Toggle invert shader on focused window'
)
-- =================================================================>
--  Cycle FX Shaders (Luma / Wavy / Chroma / Retro / Posterize / CRT / Off)
-- =================================================================>
local fx_shaders = {
  { name = 'Luma',      file = 'luma.glsl' },
  { name = 'Wavy',      file = 'wavy.glsl' },
  { name = 'Chroma',    file = 'chroma.glsl' },
  { name = 'Retro',     file = 'retro.glsl' },
  { name = 'Posterize', file = 'posterize.glsl' },
  { name = 'CRT',       file = 'crt.glsl' },
}

bind(mod .. ' + ALT + E', function()
  -- Get currently active window if any
  local w = get_active_window()
  if not w then return end
  -- Detect current FX shader directly from window tags (survives reloads, stacks independently)
  local cur = 0
  if w.tags then
    for i, s in ipairs(fx_shaders) do
      local tag_name = 'shader:' .. shader_path .. s.file
      for _, t in ipairs(w.tags) do
        if (t == tag_name) then
          cur = i
          break
        end
      end
      if cur ~= 0 then break end
    end
  end
  local nxt = (cur + 1) % (#fx_shaders + 1)
  if cur ~= 0 then
    dispatch(window.tag({ window = 'address:' .. w.address, tag = '-shader:' .. shader_path .. fx_shaders[cur].file }))
  end
  if nxt ~= 0 then
    dispatch(window.tag({ window = 'address:' .. w.address, tag = '+shader:' .. shader_path .. fx_shaders[nxt].file }))
    osd.message('FX Shader: ' .. fx_shaders[nxt].name)
  else
    osd.message('FX Shader: Off')
  end
end, { description = 'Cycle FX shaders (Luma, Wavy, Chroma, Retro, Posterize, CRT, Off) on focused window' })
-- =================================================================>
--  Toggle Privacy Shader (Stacked via +shader tag)
-- =================================================================>
bind(mod .. ' + ALT + B', function()
  local w = get_active_window()
  if not w then return end
  local tag_name = 'shader:' .. shader_path .. 'privacy.glsl'
  local has_privacy = false
  if w.tags then
    for _, t in ipairs(w.tags) do
      if (t == tag_name) then
        has_privacy = true
        break
      end
    end
  end
  if has_privacy then
    dispatch(window.tag({ window = 'address:' .. w.address, tag = '-' .. tag_name }))
    osd.message('Privacy Shader: Off')
  else
    dispatch(window.tag({ window = 'address:' .. w.address, tag = '+' .. tag_name }))
    osd.message('Privacy Shader: On')
  end
end, { description = 'Toggle privacy blur shader on focused window' })
-- =================================================================>
--  Pause Process
-- =================================================================>
bind(mod .. ' + Pause', function()
  -- Get currently active window if any
  local w = get_active_window()
  if not w then return end
  -- Define the shader to apply when paused
  local shader = shader_path .. 'grayscale.glsl'
  -- Check if the window is already tagged as paused
  local is_paused = false
  if w.tags then
    for _, t in ipairs(w.tags) do
      if (t == 'paused') then
        is_paused = true
        break
      end
    end
  end
  -- Switch on paused state
  if is_paused then
    -- Resume process, remove state tag, and remove shader
    dispatch(exec('kill -CONT ' .. w.pid))
    dispatch(window.tag({ window = 'address:' .. w.address, tag = '-paused' }))
    osd.message('Process Resumed')
  else
    -- Suspend process, add state tag, and apply shader
    dispatch(exec('kill -STOP ' .. w.pid))
    dispatch(window.tag({ window = 'address:' .. w.address, tag = '+paused' }))
    osd.message('Process Paused')
  end
  -- Use plugin dispatcher
  hl.plugin.HyprWindowShade.togglewindowshader(shader)
end, { description = 'Toggle pause for focused window process' })
-- =================================================================>
--  [Binds] Global Keyboard (General):
-- =================================================================>
--  Auxiliar Function
-- =================================================================>
local function apply_power_mode(target)
  -- Toggle logic for target state
  target = (power_state == target) and 0 or target
  -- Cache original settings before we alter them for the first time
  if (power_state == 0) and (target ~= 0) then
    local blur = get_config('decoration.blur.enabled')
    config_cache.blur = (blur == nil) and true or blur
    config_cache.active_opacity = get_config('decoration.active_opacity') or 1.0
    config_cache.inactive_opacity = get_config('decoration.inactive_opacity') or 1.0
    local anim = get_config('animations.enabled')
    config_cache.animations = (anim == nil) and true or anim
  end
  -- Update global state
  power_state = target
  -- Show OSD message
  local mode_name = (target == 1) and 'Lite' or (target == 2) and 'Ultra Lite' or 'Normal'
  osd.message('Power Mode: ' .. mode_name)
  -- Switch on target power state
  if (target == 0) then
    -- Normal mode: Restore to cached defaults
    config({ ['decoration.blur.enabled'] = config_cache.blur })
    config({ ['decoration.active_opacity'] = config_cache.active_opacity })
    config({ ['decoration.inactive_opacity'] = config_cache.inactive_opacity })
    config({ ['animations.enabled'] = config_cache.animations })
  elseif (target == 1) then
    -- Lite mode: Disable blur and transparency (leave animations alone)
    config({ ['decoration.blur.enabled'] = false })
    config({ ['decoration.active_opacity'] = 1.0 })
    config({ ['decoration.inactive_opacity'] = 1.0 })
    config({ ['animations.enabled'] = config_cache.animations })
  elseif (target == 2) then
    -- Ultra Lite mode: Disable blur, transparency, and animations
    config({ ['decoration.blur.enabled'] = false })
    config({ ['decoration.active_opacity'] = 1.0 })
    config({ ['decoration.inactive_opacity'] = 1.0 })
    config({ ['animations.enabled'] = false })
  end
end
-- =================================================================>
--  Desktop Actions
-- =================================================================>
bind(mod .. ' + Less', exec(actions.desktop.toggle_statusbar), { description = 'Toggle status bar' })
-- =================================================================>
--  Nightlight & Caffeine
-- =================================================================>
bind_dual(
  mod .. ' + N',
  function()
    dispatch(exec(actions.states.nightlight))
    osd.message('Nightlight Toggled')
  end,
  'Toggle nightlight',
  function()
    dispatch(exec(actions.states.caffeine))
    osd.message('Caffeine Toggled')
  end,
  'Toggle caffeine mode'
)
-- =================================================================>
--  Toggle Performance Modes
-- =================================================================>
bind_dual(
  mod .. ' + F12',
  function()
    -- Toggle Lite Mode
    apply_power_mode(1)
  end,
  'Toggle battery saving mode',
  function()
    -- Toggle Ultra Lite Mode
    apply_power_mode(2)
  end,
  'Toggle ultra battery saving mode'
)
-- =================================================================>
--  Show Desktop
-- =================================================================>
bind(mod .. ' + D', function() toggle_stash_all('desktop') end, { description = 'Hide/show desktop' })
-- =================================================================>
--  Toggle Gaps
-- =================================================================>
bind(mod .. ' + ALT + G', function()
  -- Cache original settings on first toggle
  if gaps_active and not gaps_cache.in_size then
    gaps_cache.in_size = tonumber(get_config('general.gaps_in')) or 5
    gaps_cache.out_size = tonumber(get_config('general.gaps_out')) or 10
    gaps_cache.border = tonumber(get_config('general.border_size')) or 2
    gaps_cache.rounding = tonumber(get_config('decoration.rounding')) or 12
  end
  -- Toggle state
  gaps_active = not gaps_active
  osd.message(gaps_active and 'Gaps: Enabled' or 'Gaps: Disabled')
  -- Switch on state
  if gaps_active then
    -- Restore original values
    config({
      ['general.gaps_in'] = gaps_cache.in_size,
      ['general.gaps_out'] = gaps_cache.out_size,
      ['general.border_size'] = gaps_cache.border,
      ['decoration.rounding'] = gaps_cache.rounding
    })
  else
    -- Zero out all layout spacing and rounding
    config({
      ['general.gaps_in'] = 0,
      ['general.gaps_out'] = 0,
      ['general.border_size'] = 0,
      ['decoration.rounding'] = 0
    })
  end
end, { description = 'Toggle windows gaps and borders' })
-- =================================================================>
--  Toggle Opaque (Opacity to 1)
-- =================================================================>
bind(mod .. ' + O', window.set_prop({ prop = 'opaque', value = 'toggle' }), { description = 'Toggle opacity to 1 for focused window' })
-- =================================================================>
--  Close All Windows
-- =================================================================>
bind(mod .. ' + CTRL + SHIFT + Q', function()
  for _, w in ipairs(get_windows()) do
    dispatch(window.close({ window = 'address:' .. w.address }))
  end
end, { description = 'Close all windows gracefully', long_press = true })
-- =================================================================>
--  Mouse Magnifier
-- =================================================================>
bind(mod .. ' + ALT + Z', function()
  -- Toggle state
  magnifier_active = not magnifier_active
  osd.message(magnifier_active and 'Magnifier: 2.0x' or 'Magnifier: 1.0x')
  -- Switch on state
  if magnifier_active then
    config({ cursor = { zoom_factor = 2.0 } })
  else
    config({ cursor = { zoom_factor = 1.0 } })
  end
end, { description = 'Toggle screen magnifier zoom' })
-- =================================================================>
--  [Binds] Global Keyboard (Applications):
-- =================================================================>
bind(mod .. ' + S', exec(apps.launcher), { description = 'Open launcher' })
bind(mod .. ' + T', exec(apps.terminal), { description = 'Open terminal' })
bind(mod .. ' + K', exec(apps.calculator), { description = 'Open calculator' })
bind(mod .. ' + W', exec(apps.web_browser), { description = 'Open web browser' })
bind(mod .. ' + C', exec(apps.code_editor), { description = 'Open code editor' })
bind(mod .. ' + F', exec(apps.file_manager), { description = 'Open file manager' })
bind(mod .. ' + M', exec(apps.music_player), { description = 'Open music player' })
bind(mod .. ' + Y', exec(apps.color_picker), { description = 'Open color picker' })
bind(mod .. ' + G', exec(apps.game_launcher), { description = 'Open game launcher' })
bind(mod .. ' + V', exec(apps.audio_manager), { description = 'Open audio manager' })
bind(mod .. ' + R', exec(apps.system_monitor), { description = 'Open system monitor' })
bind(mod .. ' + I', exec(apps.network_manager), { description = 'Open network manager' })
bind(mod .. ' + B', exec(apps.bluetooth_manager), { description = 'Open bluetooth manager' })
bind(mod .. ' + X', exec(apps.clipboard_manager), { description = 'Open clipboard manager' })
-- =================================================================>
bind_dual(
  mod .. ' + H',
  dsp(exec([[dash -c '
    # Store history JSON to prevent index shifting while rofi is open
    HISTORY=$(dunstctl history)
    # Fetch from the cached history
    NOTIFS=$(printf "%s" "$HISTORY" | jq -r ".data[0][] | \"[\(.appname.data)] \(.summary.data): \(.body.data)\t\(.appname.data)\" | gsub(\"<[^>]+>\"; \"\") | gsub(\"\n\"; \" \")")
    # Handle empty history
    if [ -z "$NOTIFS" ]; then
        rofi -e "Notification history is empty..."
        exit 0
    fi
    # Capture the selection index
    INDEX=$(printf "%s\n" "$NOTIFS" | awk -F"\t" "{printf \"%s\\0icon\\x1f%s\\n\", \$1, \$2}" | rofi -dmenu -i -show-icons -format i -p "󰎟 History")
    # If the user made a selection
    if [ -n "$INDEX" ]; then
        # Extract the exact notification ID and pop it
        ID=$(printf "%s" "$HISTORY" | jq -r ".data[0][$INDEX].id.data")
        dunstctl history-pop "$ID"
    fi
  ']])), 'Open dunst history in rofi',
  function() dispatch(exec('dunstctl history-clear')) osd.message('Dunst History Cleared') end, 'Clear all dunst notifications in history'
)
-- =================================================================>
bind_dual(
  'Print',
  function()
    return dispatch(
      exec(
        format(actions.screenshot.active_monitor, get_active_monitor().name)
      )
    )
  end, 'Take fullscreen screenshot of active monitor',
  dsp(exec(actions.screenshot.area_selection)), 'Take area selection screenshot'
)
-- =================================================================>
bind(mod .. ' + Print', exec('omniscreen'), { description = 'Capture screen region and run omniscreen action' })
-- =================================================================>
--  [Binds] Global Keyboard (Brightness Actions):
-- =================================================================>
--  Up & Down
-- =================================================================>
bind('XF86MonBrightnessUp', exec(actions.brightness.up), { locked = true, repeating = true })
bind('XF86MonBrightnessDown', exec(actions.brightness.down), { locked = true, repeating = true })
-- =================================================================>
--  [Binds] Global Keyboard (Audio Actions):
-- =================================================================>
--  Mute
-- =================================================================>
bind('XF86AudioMute', function()
  dispatch(exec(actions.audio.mute))
  osd.volume()
end, { description = 'Mute current audio sink', locked = true })
-- =================================================================>
--  Volume Up & Down
-- =================================================================>
bind('XF86AudioRaiseVolume', function()
  dispatch(exec(actions.audio.volume_up))
  osd.volume()
end, { description = 'Raise volume of current audio sink', locked = true, repeating = true })
bind('XF86AudioLowerVolume', function()
  dispatch(exec(actions.audio.volume_down))
  osd.volume()
end, { description = 'Lower volume of current audio sink', locked = true, repeating = true })
-- =================================================================>
--  Toggle Play/Pause
-- =================================================================>
bind('XF86AudioPlay', exec(actions.audio.pause), { description = 'Play/pause current audio sink', locked = true })
-- =================================================================>
--  Position Increase & Decrease / Skip to Previous & Next
-- =================================================================>
bind_dual(
  'XF86AudioNext',
  dsp(exec(actions.audio.position_up)), 'Increase position of track for current audio source',
  dsp(exec(actions.audio.next_track)), 'Skip to next for current audio sink',
  { locked = true }, { locked = true }
)
-- =================================================================>
bind_dual(
  'XF86AudioPrev',
  dsp(exec(actions.audio.position_down)), 'Decrease position of track for current audio sourc',
  dsp(exec(actions.audio.previous_track)), 'Skip to previous for current audio sink',
  { locked = true }, { locked = true }
)
-- =================================================================>
--  [Binds] Global Keyboard (Focus Windows):
-- =================================================================>
--  Focus Urgent
-- =================================================================>
bind(mod .. ' + U', focus({ urgent_or_last = true }), { description = 'Focus urgent window or last focused window' })
-- =================================================================>
--  Focus Directionally
-- =================================================================>
for _, arrow in ipairs(arrows) do
  bind(mod .. ' + ' .. arrow, focus({ direction = arrow }), { description = 'Focus window in the ' .. arrow .. ' direction' })
end
-- =================================================================>
--  [Binds] Global Keyboard (Move Windows):
-- =================================================================>
--  Swap & Nudge Directionally
-- =================================================================>
local float_nudge = { up = { 0, -20 }, left = { -20, 0 }, right = { 20, 0 }, down = { 0, 20 } }
-- =================================================================>
for _, arrow in ipairs(arrows) do
  bind(mod .. ' + CTRL + ' .. arrow, function()
    -- Get currently active window if any
    local w = get_active_window()
    if not w then return end
    -- Switch on floating state
    if w.floating then
      dispatch(window.move({ x = float_nudge[arrow][1], y = float_nudge[arrow][2], relative = true }))
    else
      dispatch(window.swap({ direction = arrow }))
    end
  end, { description = 'Swap tiled window or nudge floating window in the ' .. arrow .. ' direction', repeating = true })
end
-- =================================================================>
--  Move Directionally
-- =================================================================>
for _, arrow in ipairs(arrows) do
  bind_dual(
    mod .. ' + SHIFT + ' .. arrow,
    dsp(window.move({ direction = arrow, group_aware = false })), 'Move focused window in the ' .. arrow .. ' direction',
    dsp(window.move({ direction = arrow, group_aware = true })), 'Move focused window in/out of a group in the ' .. arrow .. ' direction'
  )
end
-- =================================================================>
--  Move to Workspace
-- =================================================================>
bind_dual(
  mod .. ' + ALT + SHIFT + Right',
  dsp(move({ workspace = 'r+1', follow = false })), 'Move focused window to next workspace on monitor',
  dsp(move({ workspace = 'r+1', follow = true })), 'Move focused window to next workspace on monitor and follow it'
)
-- =================================================================>
bind_dual(
  mod .. ' + ALT + SHIFT + Left',
  dsp(move({ workspace = 'r-1', follow = false })), 'Move focused window to previous workspace on monitor',
  dsp(move({ workspace = 'r-1', follow = true })), 'Move focused window to previous workspace on monitor and follow it'
)
-- =================================================================>
for ws = 1, workspaces do
  bind_dual(
    mod .. ' + CTRL + ' .. (ws % 10),
    dsp(move({ workspace = ws, follow = false })), 'Move focused window to workspace ' .. ws,
    dsp(move({ workspace = ws, follow = true })), 'Move focused window to workspace ' .. ws .. ' and follow it'
  )
end
-- =================================================================>
--  Move to Monitor
-- =================================================================>
bind_dual(
  mod .. ' + ALT + SHIFT + Up',
  dsp(window.move({ monitor = '+1', follow = false })), 'Move focused window to monitor above',
  dsp(window.move({ monitor = '+1', follow = true })), 'Move focused window to monitor above and follow'
)
-- =================================================================>
bind_dual(
  mod .. ' + ALT + SHIFT + Down',
  dsp(window.move({ monitor = '-1', follow = false })), 'Move focused window to monitor below',
  dsp(window.move({ monitor = '-1', follow = true })), 'Move focused window to monitor below and follow'
)
-- =================================================================>
--  Move Up & Down the Z-Order
-- =================================================================>
bind_dual(
  mod .. ' + CTRL + Z',
  dsp(window.alter_zorder({ mode = 'top' })), 'Move focused window up the z-order',
  dsp(window.alter_zorder({ mode = 'bottom' })), 'Move focused window down the z-order'
)
-- =================================================================>
--  Pull to Context
-- =================================================================>
local function reset_pull_listener()
  if pull_event_listener then
    pull_event_listener:remove()
    pull_event_listener = nil
  end
end
_G.reset_pull_listener = reset_pull_listener

bind_dual(
  mod .. ' + ALT + P',
  function()
    -- Avoid execution whilst event listener is active
    if pull_event_listener then return end
    -- Get pull event listener
    pull_event_listener = get_pull_listener()
    -- Use dash to select client with rofi and set its tags and move to active workspace
    dispatch(exec([=[dash -c '
      RAW_DATA=$(hyprctl clients -j | jq -r ".[] | \"\(.class) | \(.title) | \(.address)\t\(.class)\"")
      if [ -n "$RAW_DATA" ]; then
        ADDR=$(printf "%s\n" "$RAW_DATA" | awk -F"\t" "{printf \"%s\\0icon\\x1f%s\\n\", \$1, \$2}" | rofi -dmenu -i -show-icons -p "Pull" | awk -F" | " "{print \$NF}")
        if [ -n "$ADDR" ]; then
          ORIG=$(hyprctl clients -j | jq -r ".[] | select(.address==\"${ADDR}\") | .workspace.name")
          hyprctl eval "hl.dispatch(hl.dsp.window.tag({ window = [[address:${ADDR}]], tag = [[+pulled]] }))"
          hyprctl eval "hl.dispatch(hl.dsp.window.tag({ window = [[address:${ADDR}]], tag = [[+pullorig_${ORIG}]] }))"
          hyprctl eval "hl.dispatch(hl.dsp.window.move({ window = [[address:${ADDR}]], workspace = [[m+0]] }))"
        else
          hyprctl eval "reset_pull_listener()"
        fi
      else
        hyprctl eval "reset_pull_listener()"
      fi
    ']=]))
  end, 'Transiently pull window to current workspace',
  function()
    -- Use dash to select client with rofi and evaluate Lua wrapper command dynamically
    dispatch(exec([=[dash -c '
      RAW_DATA=$(hyprctl clients -j | jq -r ".[] | \"\(.class) | \(.title) | \(.address)\t\(.class)\"")
      if [ -n "$RAW_DATA" ]; then
        ADDR=$(printf "%s\n" "$RAW_DATA" | awk -F"\t" "{printf \"%s\\0icon\\x1f%s\\n\", \$1, \$2}" | rofi -dmenu -i -show-icons -p "Pull" | awk -F" | " "{print \$NF}")
        if [ -n "$ADDR" ]; then
          hyprctl eval "hl.dispatch(hl.dsp.window.move({ window = [[address:${ADDR}]], workspace = [[m+0]] }))"
        else
          hyprctl eval "reset_pull_listener()"
        fi
      else
        hyprctl eval "reset_pull_listener()"
      fi
    ']=]))
  end, 'Permanently pull window to current workspace'
)
-- =================================================================>
--  [Binds] Global Keyboard (Resize Windows):
-- =================================================================>
bind(mod .. ' + SHIFT + R', submap('resize'), { description = 'Enter window resize mode' })
-- =================================================================>
define_submap('resize', function()
  -- Resize using arrow
  bind('Up', window.resize({ x = 0, y = -15, relative = true }), { repeating = true })
  bind('Down', window.resize({ x = 0, y = 15, relative = true }), { repeating = true })
  bind('Left', window.resize({ x = -25, y = 0, relative = true }), { repeating = true })
  bind('Right', window.resize({ x = 25, y = 0, relative = true }), { repeating = true })
  -- Exit cleanly
  bind('Escape', submap('reset'), { description = 'Exit resize mode' })
  bind('Return', submap('reset'), { description = 'Exit resize mode' })
  -- Catch-All
  bind('catchall', submap('reset'), { description = 'Exit resize mode' })
end)
-- =================================================================>
--  [Binds] Global Keyboard (Focus Workspaces):
-- =================================================================>
--  Focus Previous & Next
-- =================================================================>
bind(mod .. ' + ALT + Up', wkfocus({ workspace = 'm+1' }), { description = 'Focus next non-empty workspace of focused monitor' })
bind(mod .. ' + ALT + Down', wkfocus({ workspace = 'm-1' }), { description = 'Focus previous non-empty workspace of focused monitor' })
-- =================================================================>
bind(mod .. ' + ALT + Right', wkfocus({ workspace = 'r+1' }), { description = 'Focus next workspace of focused monitor' })
bind(mod .. ' + ALT + Left', wkfocus({ workspace = 'r-1' }), { description = 'Focus previous workspace of focused monitor' })
-- =================================================================>
--  Focus by Index
-- =================================================================>
for ws = 1, workspaces do
  bind(mod .. ' + ' .. (ws % 10), wkfocus({ workspace = ws }), { description = 'Focus workspace ' .. ws })
end
-- =================================================================>
--  Link Monitors Workspaces Focus
-- =================================================================>
bind(mod .. ' + ALT + L', function()
  -- Get active monitors
  local monitors = get_monitors()
  -- Ensure we have at least two to link
  if (#monitors < 2) then return end
  -- Get last two focused monitors names
  local ws1 = monitors[1].active_workspace.name
  local ws2 = monitors[2].active_workspace.name
  -- Toggle active link between the two workspaces
  if (linked_workspaces[ws1] == ws2) then
    -- Remove link
    linked_workspaces[ws1] = nil
    linked_workspaces[ws2] = nil
  else
    -- Create link
    linked_workspaces[ws1] = ws2
    linked_workspaces[ws2] = ws1
  end
  -- Check if we have any linked workspaces
  if (next(linked_workspaces) ~= nil) then
    if not link_event_listener then
      link_event_listener = get_link_listener()
    end
    osd.message('Monitors Linked')
  else
    -- Clean up listener immediately
    if link_event_listener then
      link_event_listener:remove()
      link_event_listener = nil
    end
    if link_timer then
      link_timer:set_enabled(false)
      link_timer = nil
    end
    osd.message('Monitors Unlinked')
  end
end, { description = 'Toggle focus link between active workspaces on last two focused monitors' })
-- =================================================================>
--  [Binds] Global Keyboard (Special Workspaces):
-- =================================================================>
--  Auxiliar Function
-- =================================================================>
local function toggle_special_ws(ws_name)
  -- Get currently active window if any
  local w = get_active_window()
  if w and (w.workspace.name == ('special:' .. ws_name)) then
    -- Send to current workspace
    dispatch(window.move({ workspace = 'm+0', follow = false }))
  else
    -- Send to special workspace
    dispatch(window.move({ workspace = 'special:' .. ws_name, follow = false }))
  end
end
-- =================================================================>
--  Primary Custom Special Workspace
-- =================================================================>
bind_dual(
  mod .. ' + Return',
  dsp(workspace.toggle_special('primary')), 'Toggle primary special workspace',
  function() toggle_special_ws('primary') end, 'Send window to/from primary special workspace'
)
-- =================================================================>
--  Secondary Custom Special Workspace
-- =================================================================>
bind_dual(
  mod .. ' + BackSpace',
  dsp(workspace.toggle_special('secondary')), 'Toggle secondary special workspace',
  function() toggle_special_ws('secondary') end, 'Send window to/from secondary special workspace'
)
-- =================================================================>
--  Hidden Workspaces
-- =================================================================>
bind_dual(
  mod .. ' + ALT + H',
  dsp(workspace.toggle_special('hidden')), 'Toggle hidden workspace to view minimized windows',
  function()
    local m = get_active_monitor()
    local privacy_tag = 'shader:' .. shader_path .. 'privacy.glsl'
    local opening = not (m and m.special_workspace and m.special_workspace.name == 'special:secret')
    for _, w in ipairs(get_windows()) do
      if w.workspace and w.workspace.name == 'special:secret' then
        dispatch(window.tag({ window = 'address:' .. w.address, tag = (opening and '-' or '+') .. privacy_tag }))
      end
    end
    dispatch(workspace.toggle_special('secret'))
  end, 'Toggle secret workspace to view secretly hidden windows'
)
-- =================================================================>
--  [Binds] Global Keyboard (Move Workspaces):
-- =================================================================>
--  Swap Monitors / Toggle Swallowing
-- =================================================================>
bind_dual(
  mod .. ' + ALT + S',
  function()
    -- Get active monitors
    local monitors = get_monitors()
    -- Only take action if we have exactly two monitors
    if #monitors ~= 2 then return end
    -- Get IDs of the active workspaces of the two monitors
    local ws1 = monitors[1].active_workspace.id
    local ws2 = monitors[2].active_workspace.id
    -- Switch workspaces of the two monitors
    dispatch(
      workspace.swap_monitors({ monitor1 = monitors[1].name, monitor2 = monitors[2].name })
    )
    -- Swap IDs using a temporary ID (Avoids breaking Hyprsplit)
    dispatch(workspace.change_id({ workspace = ws1, id = 25852 }))
    dispatch(workspace.change_id({ workspace = ws2, id = ws1 }))
    return dispatch(workspace.change_id({ workspace = 25852, id = ws2 }))
  end, 'Swap current active workspaces between monitors',
  dsp(window.toggle_swallow()), 'Toggle visibility of swallowed windows'
)
-- =================================================================>
--  [Binds] Global Keyboard (Change Layouts):
-- =================================================================>
--  Auxiliar Functions
-- =================================================================>
local function get_layout()
  -- Get currently active workspace if any
  local ws = get_active_workspace()
  if not ws then return end
  -- Get layout of currently active workspace with fallbacks
  return (ws and ws.tiled_layout) or get_config('general.layout') or 'dwindle'
end
-- =================================================================>
local function set_layout(ly)
  -- Get currently active workspace if any
  local ws = get_active_workspace()
  if not ws then return end
  osd.message('Layout: ' .. ly:gsub("^%l", string.upper))
  -- Set layout using workspace rule
  return workspace_rule({
    workspace = tostring(ws.id),
    layout = ly
  })
end
-- =================================================================>
--  Select Specific
-- =================================================================>
bind(mod .. ' + SHIFT + M', function() set_layout('master') end, { description = 'Switch layout of currently active workspace to master layout' })
bind(mod .. ' + SHIFT + F', function() set_layout('monocle') end, { description = 'Switch layout of currently active workspace to monocle layout' })
bind(mod .. ' + SHIFT + D', function() set_layout('dwindle') end, { description = 'Switch layout of currently active workspace to dwindle layout' })
bind(mod .. ' + SHIFT + S', function() set_layout('scrolling') end, { description = 'Switch layout of currently active workspace to scrolling layout' })
bind(mod .. ' + SHIFT + Space', function()
  -- Get currently active workspace if any
  local ws = get_active_workspace()
  if not ws then return end
  -- Get currently active workspace id
  local ws_id = tostring(ws.id)
  -- Create window rule for workspace
  if not ws_float_rules[ws_id] then
    ws_float_rules[ws_id] = window_rule({
      name = 'float_ws_' .. ws_id,
      match = { workspace = ws_id },
      tag = '+layout_float',
      float = true
    })
    ws_float_rules[ws_id]:set_enabled(false)
  end
  -- Get current rule state
  local rule = ws_float_rules[ws_id]
  local is_enabling = (not rule:is_enabled())
  -- Get list of windows in current workspace
  local ws_windows = get_windows({ workspace = ws })
  -- Switch on enable/disable action
  if is_enabling then
    -- Enable rule for NEW windows
    rule:set_enabled(true)
    -- Sweep CURRENT windows to float
    for _, w in ipairs(ws_windows) do
      dispatch(window.float({ window = 'address:' .. w.address, action = 'on' }))
      dispatch(window.tag({ window = 'address:' .. w.address, tag = '+layout_float' }))
    end
  else
    -- Sweep CURRENT windows to tile
    for _, w in ipairs(ws_windows) do
      -- Check if the window has our tag
      if w.tags then
        for _, t in ipairs(w.tags) do
          -- Dynamic tags generated by rules end in an asterisk
          if (t == 'layout_float') or (t == 'layout_float*') then
            dispatch(window.float({ window = 'address:' .. w.address, action = 'off' }))
            dispatch(window.tag({ window = 'address:' .. w.address, tag = '-layout_float' }))
            break
          end
        end
      end
    end
    -- Disable rule for NEW windows
    rule:set_enabled(false)
  end
end, { description = 'Toggle floating layout for the active workspace' })
-- =================================================================>
--  Switch to Previous & Next
-- =================================================================>
local lys = gears.bicyclical({ "dwindle", "master", "scrolling", "monocle" })
-- =================================================================>
bind(mod .. ' + CTRL + ALT + Right', function()
  -- Get layout of currently active workspace
  local ly = get_layout()
  -- Set layout to next in list
  return set_layout(lys[lys[ly] + 1])
end, { description = 'Switch layout of currently active workspace to next in line' })
-- =================================================================>
bind(mod .. ' + CTRL + ALT + Left', function()
  -- Get layout of currently active workspace
  local ly = get_layout()
  -- Set layout to previous in list
  return set_layout(lys[lys[ly] - 1])
end, { description = 'Switch layout of currently active workspace to previous in line' })
-- =================================================================>
--  [Binds] Global Keyboard (Grouped Windows):
-- =================================================================>
--  Cycle Tabs / Order Tabs
-- =================================================================>
bind_dual(
  mod .. ' + TAB',
  dsp(group.next()), 'Switch to the next window in the group',
  dsp(group.move_window({ forward = true })), 'Move a window forward in the group order'
)
-- =================================================================>
bind_dual(
  mod .. ' + SHIFT + TAB',
  dsp(group.prev()), 'Switch to the previous window in the group',
  dsp(group.move_window({ forward = false })), 'Move a window backward in the group order'
)
-- =================================================================>
--  Group Management
-- =================================================================>
bind_dual(
  mod .. ' + SHIFT + G',
  dsp(group.toggle()), 'Toggle group for focused window',
  dsp(group.lock()), 'Lock the active group'
)
-- =================================================================>
--  Jump to Tab (Index)
-- =================================================================>
for ix = 0, 9 do
  bind_dual(
    mod .. ' + SHIFT + ' .. ix,
    dsp(group.active({ index = ix })), 'Focus window number ' .. ix .. ' in the active group',
    function()
      local w = get_active_window()
      -- Ensure correct context
      if not w or not w.group then return end
      -- Get current index in group
      local current_ix = w.group.current_index
      local delta = (ix - current_ix)
      -- Execute the move_window dispatcher delta times in the correct direction
      for _ = 1, math.abs(delta) do dispatch(group.move_window({ forward = (delta > 0) })) end
    end, 'Move current tab to position ' .. ix .. ' in the active group'
  )
end
-- =================================================================>
--  [Binds] Global Keyboard (Smart Layout Controls):
-- =================================================================>
--  Auxiliar Functions
-- =================================================================>
local function set_master_orientation(ori)
  -- Get currently active workspace
  local ws = get_active_workspace()
  if not ws then return end
  osd.message('Orientation: ' .. ori:gsub('^orientation%s*', ''):gsub('^%l', string.upper))
  -- Set layout direction using layout message
  dispatch(layout(ori))
  dispatch(submap('reset'))
end
-- =================================================================>
local function set_scrolling_direction(dir)
  -- Get currently active workspace
  local ws = get_active_workspace()
  if not ws then return end
  osd.message('Direction: ' .. dir:gsub("^%l", string.upper))
  dispatch(submap('reset'))
  -- Set layout direction using workspace rule
  return workspace_rule({
    workspace = tostring(ws.id),
    layout_opts = { direction = dir }
  })
end
-- =================================================================>
--  Focus-related (Contextual) / Move-related (Contextual)
-- =================================================================>
bind_dual(
  mod .. ' + A',
  function()
    -- Get layout of currently active workspace
    local ly = get_layout()
    -- Switch on layout
    if (ly == 'master') then
      -- Focus master allowing to return to previous by repeating keybinding
      return dispatch(layout('focusmaster previous'))
    elseif (ly == 'scrolling') then
      -- Expand current window to take remaining free space on monitor
      return dispatch(layout('fit expand'))
    elseif (ly == 'monocle') then
      -- Focus next window in monocle layout
      return dispatch(layout('cyclenext'))
    end
  end, 'Focus layout master/expanded/next',
  function()
    -- Get layout of currently active workspace
    local ly = get_layout()
    -- Switch on layout
    if (ly == 'master') then
      -- Swap current window with master and keep its focus
      return dispatch(layout('swapwithmaster auto'))
    elseif (ly == 'dwindle') then
      -- Move current window to root
      return dispatch(layout('movetoroot'))
    elseif (ly == 'scrolling') then
      -- Fit currently active column fully into view
      return dispatch(layout('fit active'))
    elseif (ly == 'monocle') then
      -- Focus previous window in monocle layout
      return dispatch(layout('cycleprev'))
    end
  end, 'Extract to root/master/active or focus previous'
)
-- =================================================================>
--  Structural Shifts (Contextual)
-- =================================================================>
bind_dual(
  mod .. ' + ALT + X',
  function()
    -- Get layout of currently active workspace
    local ly = get_layout()
    -- Switch on layout
    if (ly == 'dwindle') then
      -- Toggle split between side-by-side and top-and-bottom
      return dispatch(layout('swapsplit'))
    elseif (ly == 'scrolling') then
      -- Expel if not alone, consume if alone in a column
      return dispatch(layout('fit active'))
    end
  end, 'Toggle layout structure (swapsplit or fit active)',
  function()
    -- Get layout of currently active workspace
    local ly = get_layout()
    -- Switch on layout
    if (ly == 'dwindle') then
      -- Toggle split between side-by-side and top-and-bottom
      return dispatch(layout('togglesplit'))
    elseif (ly == 'scrolling') then
      -- Expel if not alone, consume if alone in a column
      return dispatch(layout('fit all'))
    end
  end, 'Toggle layout structure (togglesplit split or fit all)'
)
-- =================================================================>
--  Master Orientation
-- =================================================================>
bind(mod .. ' + ALT + O', function()
  -- Get layout of currently active workspace
  local ly = get_layout()
  -- Route to the correct layout-specific submap
  if (ly == 'master') then
    return dispatch(submap('master_orientation'))
  elseif (ly == 'scrolling') then
    return dispatch(submap('scrolling_direction'))
  end
end, { description = 'Enter layout orientation/direction submap of master or scrolling layout' })
-- =================================================================>
define_submap('master_orientation', function()
  bind('Up', function() set_master_orientation('orientationtop') end, { description = 'Set Master area to Top' })
  bind('Down', function() set_master_orientation('orientationbottom') end, { description = 'Set Master area to Bottom' })
  bind('Left', function() set_master_orientation('orientationleft') end, { description = 'Set Master area to Left' })
  bind('Right', function() set_master_orientation('orientationright') end, { description = 'Set Master area to Right' })
  bind('C', function() set_master_orientation('orientationcenter') end, { description = 'Set Master area to Center' })
  bind('Return', function() set_master_orientation('orientationcenter') end, { description = 'Set Master area to Center' })
  -- Exit cleanly
  bind('Escape', submap('reset'), { description = 'Exit submap' })
  bind('catchall', submap('reset'), { description = 'Exit submap' })
end)
-- =================================================================>
define_submap('scrolling_direction', function()
  bind('Up', function() set_scrolling_direction('up') end, { description = 'Set Scrolling direction to Up' })
  bind('Down', function() set_scrolling_direction('down') end, { description = 'Set Scrolling direction to Down' })
  bind('Left', function() set_scrolling_direction('left') end, { description = 'Set Scrolling direction to Left' })
  bind('Right', function() set_scrolling_direction('right') end, { description = 'Set Scrolling direction to Right' })
  -- Exit cleanly
  bind('Escape', submap('reset'), { description = 'Exit submap' })
  bind('catchall', submap('reset'), { description = 'Exit submap' })
end)
-- =================================================================>
--  Scrolling Expel & Promote / Scrolling Navigation
-- =================================================================>
bind_dual(
  mod .. ' + Home',
  function()
    -- Filter non-scrolling layouts
    if (get_layout() == 'scrolling') then dispatch(layout('consume_or_expel next')) end
  end, 'Pop window backwards in scrolling layout',
  function()
    -- Filter non-scrolling layouts
    if (get_layout() == 'scrolling') then dispatch(layout('fit tobeg')) end
  end, 'Focus beginning of scrolling layout'
)
-- =================================================================>
bind_dual(
  mod .. ' + End',
  function()
    -- Filter non-scrolling layouts
    if (get_layout() == 'scrolling') then dispatch(layout('consume_or_expel prev')) end
  end, 'Pop window forwards in scrolling layout',
  function()
    -- Filter non-scrolling layouts
    if (get_layout() == 'scrolling') then dispatch(layout('fit toend')) end
  end, 'Focus end of scrolling layout'
)
-- =================================================================>
--  Scrolling Layout Move
-- =================================================================>
bind(mod .. ' + SHIFT + mouse_down', function()
  -- Filter non-scrolling layouts
  if (get_layout() == 'scrolling') then dispatch(layout('move +col')) end
end, { description = 'Move scrolling layout forwards' })
bind(mod .. ' + SHIFT + mouse_up', function()
  -- Filter non-scrolling layouts
  if (get_layout() == 'scrolling') then dispatch(layout('move -col')) end
end, { description = 'Move scrolling layout backwards' })
-- =================================================================>
--  Scrolling Lock Scrolling
-- =================================================================>
bind('Scroll_Lock', function()
  -- Filter non-scrolling layouts
  if (get_layout() == 'scrolling') then
    dispatch(layout('inhibit_scroll'))
    osd.message('Scroll Lock Toggle')
  end
end, { description = 'Toggle scrolling lock for scroll layout', ignore_mods = true, release = true })
-- =================================================================>
--  Reset Ratios (Contextual)
-- =================================================================>
bind(mod .. ' + ALT + R', function()
  -- Get layout of currently active workspace
  local ly = get_layout()
  -- Switch on layout
  if (ly == 'master') then
    local ratio = get_config('master.mfact') or 0.55
    return dispatch(layout('mfact exact ' .. ratio))
  elseif (ly == 'dwindle') then
    local ratio = get_config('dwindle.default_split_ratio') or 1.0
    return dispatch(layout('splitratio ' .. ratio .. ' exact'))
  elseif (ly == 'scrolling') then
    local ratio = get_config('scrolling.column_width') or 0.5
    return dispatch(layout('colresize all ' .. ratio))
  end
end, { description = 'Reset layout split proportions to defaults' })
-- =================================================================>
--  [Binds] Global Keyboard (Window Tags):
-- =================================================================>
bind(mod .. ' + ALT + M', submap('mark_window'), { description = 'Enter window marking submap' })
bind(mod .. ' + ALT + J', submap('jump_mark'), { description = 'Enter window jumping submap' })
-- =================================================================>
define_submap('mark_window', function()
  for mark = 1, 10 do
    bind(tostring(mark % 10), function()
      -- Get currently active window if any
      local w = get_active_window()
      if w then
        -- Remove this specific mark from ANY window that currently has it
        dispatch(window.tag({ window = 'tag:mark_' .. mark, tag = '-mark_' .. mark }))
        -- Apply the mark to our currently active window
        dispatch(window.tag({ window = 'address:' .. w.address, tag = '+mark_' .. mark }))
        osd.message('Marked #' .. mark)
      end
      dispatch(submap('reset'))
    end, { description = 'Mark current window as ' .. mark })
  end
  bind('catchall', submap('reset'), { description = 'Cancel marking' })
end)
-- =================================================================>
define_submap('jump_mark', function()
  for mark = 1, 10 do
    bind(tostring(mark % 10), function()
      -- Focus jump using the tag selector
      dispatch(focus({ window = 'tag:mark_' .. mark }))
      osd.message('Jumped #' .. mark)
      dispatch(submap('reset'))
    end, { description = 'Jump to marked window ' .. mark })
  end
  bind('catchall', submap('reset'), { description = 'Cancel jumping' })
end)
-- =================================================================>
--  [Binds] Global Keyboard (Session Actions):
-- =================================================================>
bind(mod .. ' + SHIFT + CTRL + L', exec(actions.session.lock), { description = 'Lock session' })
bind(mod .. ' + SHIFT + CTRL + Z', exec(actions.session.suspend), { description = 'Suspend session' })
-- =================================================================>
bind(mod .. ' + Escape', function()
  toggle_stash_all('powermenu')
  dispatch(exec(actions.desktop.session_popup.show))
  dispatch(submap('powermenu'))
end, { description = 'Open power menu and enter submap' })
-- =================================================================>
define_submap('powermenu', function()
  -- Helper to hide UI, optionally reset submap & unstash windows, and execute target command
  local function close_pm(cmd, restore)
    return function()
      if restore ~= false then
        dispatch(submap('reset'))
        dispatch(exec(actions.desktop.session_popup.hide))
        unstash_all('powermenu')
      else
        dispatch(exec(actions.desktop.session_popup.hide))
      end
      if cmd then dispatch(exec(cmd)) end
    end
  end
  _G.pm_action = function(key)
    local restore = (key == 'lock' or key == 'suspend' or key == 'hibernate' or key == nil)
    close_pm(key and actions.session[key] or nil, restore)()
  end
  bind('P', close_pm(actions.session.shutdown, false), { description = 'Shutdown' })
  bind('S', close_pm(actions.session.suspend, true), { description = 'Suspend' })
  bind('H', close_pm(actions.session.hibernate, true), { description = 'Hibernate' })
  bind('E', close_pm(actions.session.exit, false), { description = 'Exit' })
  bind('R', close_pm(actions.session.restart, false), { description = 'Restart' })
  bind('L', close_pm(actions.session.lock, true), { description = 'Lock' })
  bind('Escape', close_pm(nil, true), { description = 'Hide power menu and exit submap' })
  bind('mouse:272', function() end, { non_consuming = true, description = 'Allow left-click on power menu' })
  bind('catchall', close_pm(nil, true), { description = 'Hide power menu and exit submap' })
end)
-- =================================================================>
bind_dual(
  mod .. ' + SHIFT + CTRL + F5',
  function()
    dispatch(reload_config())
    osd.message('Reloaded Config')
  end, 'Reload Hyprland',
  function()
    dispatch(reload_renderer())
    osd.message('Reloaded Renderer')
  end, 'Reload Hyprland renderer'
)
-- =================================================================>
--  [Binds] Global Keyboard (Wallpapers)
-- =================================================================>
bind(mod .. ' + ALT + Home', function()
  wallpaper:next()
end, { description = 'Switch to next wallpaper in queue' })
bind(mod .. ' + ALT + End', function()
  wallpaper:previous()
end, { description = 'Switch to previous wallpaper in queue' })
-- =================================================================>
bind_dual(
  mod .. ' + ALT + W',
  function()
    wallpaper:random()
  end, 'Switch to random wallpaper',
  function()
    local state = wallpaper.slideshow
    if state then wallpaper:pause() else wallpaper:start() end
    osd.message('Slideshow ' .. (state and 'OFF' or 'ON'))
  end, 'Toggle wallpaper slideshow'
)
-- =================================================================>
--  [Binds] Global Keyboard (OSD):
-- =================================================================>
bind('Caps_Lock', function() osd.capslock() end, { non_consuming = true, description = 'Show CapsLock OSD', ignore_mods = true, release = true })
bind('Num_Lock', function() osd.numlock() end, { non_consuming = true, description = 'Show NumLock OSD', ignore_mods = true, release = true })
-- =================================================================>
