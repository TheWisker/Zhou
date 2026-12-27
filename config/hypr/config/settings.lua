-- ===================================================================>

--   ███████╗███████╗████████╗████████╗██╗███╗   ██╗ ██████╗ ███████╗
--   ██╔════╝██╔════╝╚══██╔══╝╚══██╔══╝██║████╗  ██║██╔════╝ ██╔════╝
--   ███████╗█████╗     ██║      ██║   ██║██╔██╗ ██║██║  ███╗███████╗
--   ╚════██║██╔══╝     ██║      ██║   ██║██║╚██╗██║██║   ██║╚════██║
--   ███████║███████╗   ██║      ██║   ██║██║ ╚████║╚██████╔╝███████║
--   ╚══════╝╚══════╝   ╚═╝      ╚═╝   ╚═╝╚═╝  ╚═══╝ ╚═════╝ ╚══════╝

-- ===================================================================>
-- ======================== @author TheWisker ========================>
-- =================== https://github.com/TheWisker ==================>
-- ===================================================================>
--  [Imports] Hyprland:
-- ===================================================================>
local config = hl.config
-- ===================================================================>
--  [Imports] Utils:
-- ===================================================================>
local utils = require('config.gears')
-- ===================================================================>
--  [Config] General:
-- ===================================================================>
config({
  general = {
    allow_tearing = false,        -- Whether to allow tearing to occur
    border_size = 2,              -- Size of the border around windows
    float_gaps = 10,              -- Gaps between windows and monitor edges for floating windows
    gaps_in = 5,                  -- Gaps between windows
    gaps_out = 10,                -- Gaps between windows and monitor edges
    gaps_workspaces = 0,          -- Gaps between workspaces
    layout = 'dwindle',           -- Which layout to use ('dwindle'/'master'/'scrolling'/'monocle')
    locale = 'es',                -- Overrides the system locale
    modal_parent_blocking = true, -- Whether parent windows of modals will not be interactive
    no_focus_fallback = false,    -- Whether to fall back to the next available window when moving focus in a direction where no window was found
    resize_corner = 0,            -- Force floating windows to use a specific corner when being resized (1-4 going clockwise from top left, 0 to disable)
    resize_on_border = false      -- Whether to resize windows by clicking and dragging on borders and gaps
  }
})
-- ===================================================================>
--  [Config] General -> Snap:
-- ===================================================================>
config({
  general = {
    snap = {
      enabled = true,         -- Whether to enable snapping for floating windows
      border_overlap = false, -- Whether windows snap such that only one border's worth of space is between them
      respect_gaps = true,    -- Whether snapping will respect gaps between windows
      monitor_gap = 10,       -- Minimum gap in pixels between window and monitor edges before snapping
      window_gap = 10         -- Minimum gap in pixels between windows before snapping
    }
  }
})
-- ===================================================================>
--  [Config] Decoration:
-- ===================================================================>
config({
  decoration = {
    active_opacity = 0.75,        -- Opacity of active windows
    border_part_of_window = true, -- Whether the window border should be a part of the window
    dim_around = 0.4,             -- How much the dim_around window rule should dim by
    dim_inactive = true,          -- Whether to dim inactive windows
    dim_modal = true,             -- Whether to dim parents of modal windows
    dim_special = 0.2,            -- How much to dim the rest of the screen by when a special workspace is open
    dim_strength = 0.1,           -- How much inactive windows should be dimmed
    fullscreen_opacity = 0.75,    -- Opacity of fullscreen windows
    inactive_opacity = 0.6,       -- Opacity of inactive windows
    rounding = 12,                -- Rounded corners' radius in layout px
    rounding_power = 2.0,         -- Adjusts the curve used for rounding corners (1.0 triangular, 2.0 circle, 4.0 squircle)
    screen_shader = nil           -- Path to a custom shader to be applied at the end of rendering
  }
})
-- ===================================================================>
--  [Config] Decoration -> Blur:
-- ===================================================================>
config({
  decoration = {
    blur = {
      enabled = true,                  -- Whether to enable kawase window background blur
      brightness = 1,                  -- Brightness modulation for blur
      contrast = 0.8916,               -- Contrast modulation for blur
      ignore_opacity = true,           -- Whether the blur layer should ignore the opacity of the window
      input_methods = false,           -- Whether to blur input methods
      input_methods_ignorealpha = 0.2, -- If pixel opacity is below the set value, will not blur input methods
      new_optimizations = true,        -- Whether to enable further optimizations to the blur
      noise = 0.0157,                  -- How much noise to apply
      passes = 3,                      -- The amount of passes to perform
      popups = true,                   -- Whether to blur popups
      popups_ignorealpha = 0.2,        -- If pixel opacity is below the set value, will not blur popups
      size = 8,                        -- Blur size (distance)
      special = true,                  -- Whether to blur behind the special workspace
      variant = 'kawase',              -- Blur pattern variant
      vibrancy = 0.1896,               -- Increase saturation of blurred colors
      vibrancy_darkness = 0.5,         -- How strong the effect of vibrancy is on dark areas
      xray = false                     -- Whether floating windows will ignore tiled windows in their blur
    }
  }
})
-- ===================================================================>
--  [Config] Decoration -> Blur -> ???:
-- ===================================================================>

-- ===================================================================>
--  [Config] Decoration -> Shadow:
-- ===================================================================>
config({
  decoration = {
    shadow = {
      enabled = true,    -- Whether to enable drop shadows on windows
      offset = { 0, 0 }, -- Shadow's rendering offset
      range = 25,        -- Shadow range in pixels
      render_power = 3,  -- In what power to render the falloff (1-4). More power, the faster the falloff
      scale = 1.0,       -- Shadow's scale
      sharp = false      -- Whether to make the shadows sharp, akin to an infinite render power
    }
  }
})
-- ===================================================================>
--  [Config] Decoration -> Glow:
-- ===================================================================>
config({
  decoration = {
    glow = {
      enabled = true,  -- Whether to enable inner glow on windows
      range = 12,      -- Glow range (size) in pixels
      render_power = 3 -- In what power to render the falloff (1-4). More power, the faster the falloff
    }
  }
})
-- ===================================================================>
--  [Config] Decoration -> Motion Blur:
-- ===================================================================>
config({
  decoration = {
    motion_blur = {
      enabled = true, -- Whether to enable motion blur on moving/resizing windows
      samples = 15    -- The amount of samples to render
    }
  }
})
-- ===================================================================>
--  [Config] Decoration -> Wobble:
-- ===================================================================>
config({
  decoration = {
    wobble = {
      enabled = true,       -- Whether to enable wobble on moving/resizing windows
      mesh = 12,            -- Amount of wobble mesh vertices per edge
      stiffness = 400,      -- Spring stiffness for wobble deformation
      damping = 20,         -- Spring damping for wobble deformation
      mass = 1,             -- Spring mass for wobble deformation
      intensity = 0.2,      -- Wobble deformation impulse multiplier
      value_epsilon = 0.25, -- Position epsilon below which wobble is considered stable
      velocity_epsilon = 2  -- Velocity epsilon below which wobble is considered stable
    }
  }
})
-- ===================================================================>
--  [Config] Animations:
-- ===================================================================>
config({
  animations = {
    enabled = true,             -- Whether to enable animations
    workspace_wraparound = true -- Whether directional workspace animations should animate as if the first and last workspaces were adjacent
  }
})
-- ===================================================================>
--  [Config] Input:
-- ===================================================================>
config({
  input = {
    accel_profile = 'adaptive',      -- Sets the cursor acceleration profile ('adaptive'/'flat'/'custom')
    emulate_discrete_scroll = 1,     -- Emulates discrete scrolling from high resolution scrolling events (0 - Disabled, 1 - Non-standard events, 2 - Force all)
    float_switch_override_focus = 1, -- Controls window focus behavior when changing tiled-to-floating and vice versa (0 - Disabled, 1 - Under cursor, 2 - Float-to-float too)
    focus_on_close = 2,              -- Controls the window focus behavior when a window is closed (0 - Next candidate, 1 - Under cursor, 2 - Most recent)
    follow_mouse = 1,                -- Specify if and how cursor movement should affect window focus (0 - Disabled, 1 - Enabled, 2 - Detached click focuses keyboard, 3 - Separate click does not focus keyboard)
    follow_mouse_shrink = 0,         -- Shrinks the inactive window hitboxes used for focus detection by the specified pixels
    follow_mouse_threshold = 0.0,    -- Smallest distance in logical pixels the mouse needs to travel for the window under it to get focused
    kb_layout = 'es',                -- Appropriate XKB keymap parameter
    mouse_refocus = true,            -- Whether mouse focus will switch to the hovered window when the pointer crosses a window boundary
    natural_scroll = false,          -- Whether to invert scrolling direction
    numlock_by_default = true,       -- Enable numlock by default
    off_window_axis_events = 1,      -- Handles axis events around a focused window (0 - Ignore, 1 - Out-of-bound coords, 2 - Fake pointer to closest, 3 - Warp cursor)
    repeat_delay = 300,              -- Delay before a held-down key is repeated, in milliseconds
    repeat_rate = 35,                -- The repeat rate for held-down keys, in repeats per second
    resolve_binds_by_sym = false,    -- Determines how keybinds act when multiple layouts are used (false - First specified layout, true - Current layout symbol)
    scroll_method = '2fg',           -- Sets the scroll method ('2fg'/'edge'/'on_button_down'/'no_scroll')
    scroll_factor = 1.0,             -- Multiplier added to scroll movement for external mice
    sensitivity = 0.5,               -- Sets the mouse input sensitivity (-1.0 to 1.0)
    special_fallthrough = false      -- Whether having only floating windows in the special workspace will not block focusing windows in the regular workspace
  }
})
-- ===================================================================>
--  [Config] Input -> Touchpad:
-- ===================================================================>
config({
  input = {
    touchpad = {
      clickfinger_behavior = false,    -- Whether physical button presses with 1, 2, or 3 fingers should be mapped to LMB, RMB, and MMB respectively
      disable_while_typing = true,     -- Whether to disable the touchpad while typing
      drag_3fg = 0,                    -- Enables three finger drag (0 - Disabled, 1 - Enabled, 2 - ...)
      drag_lock = 0,                   -- Whether lifting the finger off while dragging will not drop the dragged item (0 - Disabled, 1 - Enabled with timeout, 2 - Enabled sticky)
      middle_button_emulation = false, -- Sending LMB and RMB simultaneously will be interpreted as a middle click
      natural_scroll = true,           -- Whether to invert scrolling direction
      scroll_factor = 1.0,             -- Multiplier applied to the amount of scroll movement
      tap_and_drag = true,             -- Sets the tap and drag mode for the touchpad
      tap_to_click = true              -- Whether tapping on the touchpad with 1, 2, or 3 fingers will send LMB, RMB, and MMB respectively
    }
  }
})
-- ===================================================================>
--  [Config] Input -> Touch Device:
-- ===================================================================>
config({
  input = {
    touchdevice = {
      enabled = true -- Whether input is enabled for touch devices
    }
  }
})
-- ===================================================================>
--  [Config] Input -> Tablet:
-- ===================================================================>
config({
  input = {
    tablet = {
    }
  }
})
-- ===================================================================>
--  [Config] Input -> Tablet Tool:
-- ===================================================================>
config({
  input = {
    tablettool = {
    }
  }
})
-- ===================================================================>
--  [Config] Gestures:
-- ===================================================================>
config({
  gestures = {
    close_max_timeout = 1000,                      -- The timeout for a window to close when using a 1:1 gesture, in ms
    workspace_swipe_cancel_ratio = 0.5,            -- How much the swipe has to proceed in order to commence it
    workspace_swipe_create_new = false,            -- Whether a swipe right on the last workspace should create a new one
    workspace_swipe_direction_lock = false,        -- If enabled, switching direction will be locked when you swipe past the threshold
    workspace_swipe_direction_lock_threshold = 10, -- In pixels, the distance to swipe before direction lock activates
    workspace_swipe_distance = 300,                -- In pixels, the distance of the touchpad gesture
    workspace_swipe_forever = false,               -- If enabled, swiping will not clamp at the neighboring workspaces but continue to the further ones
    workspace_swipe_invert = true,                 -- Invert the swipe direction
    workspace_swipe_min_speed_to_force = 30,       -- Minimum speed in pixels per timepoint to force the change ignoring cancel_ratio
    workspace_swipe_touch = false,                 -- Enable workspace swiping from the edge of a touchscreen
    workspace_swipe_touch_invert = false,          -- Invert the swipe direction for touchscreens
    workspace_swipe_use_r = true                   -- If enabled, swiping will use the r prefix (ignore empty workspaces) instead of the m prefix for finding workspaces
  }
})
-- ===================================================================>
--  [Config] Gestures -> Scrolling:
-- ===================================================================>
config({
  gestures = {
    scrolling = {
      move_snap_to_grid = true, -- When releasing the scroll move gesture, whether it should try to snap to the grid
      move_snap_cursor = true   -- When releasing the scroll move gesture, whether it should snap the cursor to the newly focused window
    }
  }
})
-- ===================================================================>
--  [Config] Group:
-- ===================================================================>
config({
  group = {
    auto_group = true,                           -- Whether new windows will be automatically grouped into the focused unlocked group
    drag_into_group = 1,                         -- Whether dragging a window into an unlocked group will merge them (0 - Disabled, 1 - Enabled, 2 - Only when dragging into a groupbar)
    focus_removed_window = true,                 -- Whether Hyprland should focus on the window that has just been moved out of the group
    group_on_movetoworkspace = false,            -- Whether using hl.dsp.window.move({ workspace }) will merge the window into the workspace's solitary unlocked group
    insert_after_current = true,                 -- Whether new windows in a group spawn after current or at group tail
    merge_floated_into_tiled_on_groupbar = true, -- Whether dragging a floating window into a tiled window groupbar will merge them
    merge_groups_on_drag = true,                 -- Whether window groups can be dragged into other groups
    merge_groups_on_groupbar = false             -- Whether one group will be merged with another when dragged into its groupbar
  }
})
-- ===================================================================>
--  [Config] Groupbar:
-- ===================================================================>
config({
  group = {
    groupbar = {
      enabled = true,                   -- Whether to enable groupbars
      blur = true,                      -- Whether to apply blur to the groupbar indicators and gradients
      disable_when_only = true,         -- Whether to disable groupbar if it contains a single window
      font_family = nil,                -- Font used to display groupbar titles (uses misc.font_family if not specified)
      font_size = 10,                   -- Font size of groupbar title
      font_weight_active = 'bold',      -- Font weight of active groupbar title
      font_weight_inactive = 'normal',  -- Font weight of inactive groupbar title
      gaps_in = 2,                      -- Gap size between gradients
      gaps_out = 2,                     -- Gap size between gradients and window
      gradients = true,                 -- Whether to enable gradients
      gradient_round_only_edges = true, -- Whether to round only the gradient edges of the entire groupbar
      gradient_rounding = 2,            -- How much to round the gradients
      gradient_rounding_power = 2.0,    -- Adjusts the curve used for rounding gradient corners (1.0 triangular, 2.0 circle, 4.0 squircle)
      height = 16,                      -- Height of the groupbar
      indicator_gap = 0,                -- Height of gap between groupbar indicator and title
      indicator_height = 3,             -- Height of the groupbar indicator
      keep_upper_gap = true,            -- Add or remove upper gap
      middle_click_close = true,        -- Whether middle clicking the groupbar closes the clicked window
      priority = 3,                     -- Sets the decoration priority for groupbars
      render_titles = true,             -- Whether to render titles in the group bar decoration
      round_only_edges = true,          -- Round only the indicator edges of the entire groupbar
      rounding = 1,                     -- How much to round the indicator
      rounding_power = 2.0,             -- Adjusts the curve used for rounding groupbar corners (1.0 triangular, 2.0 circle, 4.0 squircle)
      scrolling = true,                 -- Whether scrolling in the groupbar changes group active window
      stacked = false,                  -- Whether to render the groupbar as a vertical stack
      text_offset = 0,                  -- Adjust vertical position for titles
      text_padding = 8                  -- Set horizontal padding for titles
    }
  }
})
-- ===================================================================>
--  [Config] Misc:
-- ===================================================================>
config({
  misc = {
    allow_session_lock_restore = false,     -- Whether to allow you to restart a lock screen app in case it crashes
    always_follow_on_dnd = true,            -- Whether to make mouse focus follow the mouse when dragging and dropping
    animate_manual_resizes = true,          -- Whether to animate manual window resizes/moves
    animate_mouse_windowdragging = true,    -- Whether to animate windows being dragged by mouse
    anr_missed_pings = 10,                  -- Number of missed pings before showing the ANR dialog (1-20)
    bell_sound = 'default',                 -- Path to custom wav/ogg system bell ('none' to mute, 'default' for system)
    close_special_on_empty = true,          -- Whether to close the special workspace if the last window is removed
    disable_autoreload = true,              -- Whether to not reload config automatically on config save
    disable_hyprland_guiutils_check = true, -- Whether to disable the warning if hyprland-guiutils is not installed
    disable_hyprland_logo = true,           -- Whether to disable the random Hyprland logo/anime girl background
    disable_scale_notification = false,     -- Whether to disable notification popup when a monitor fails to set a suitable scale
    disable_splash_rendering = true,        -- Whether to disable the Hyprland splash rendering text on the background
    disable_watchdog_warning = false,       -- Whether to disable the warning about not using start-hyprland
    disable_xdg_env_checks = false,         -- Whether to disable the warning if XDG environment is externally managed
    enable_anr_dialog = true,               -- Whether to enable the ANR (app not responding) dialog when your apps hang
    enable_swallow = true,                  -- Whether to enable window swallowing
    exit_window_retains_fullscreen = 2,     -- Whether closing a fullscreen window makes the next focused window to be fullscreened (0 - Disabled, 1 - Enabled, 2 - Only grouped, 3 - Only non-grouped)
    float_force_onscreen = 0,               -- Whether existing floating windows should be constrained to stay on-screen (0 - No constraints, 1 - Partially onscreen, 2 - Fully onscreen)
    new_float_force_onscreen = 2,           -- Same as float_force_onscreen but specifically for newly-spawned floating windows (0 - No constraints, 1 - Partially onscreen, 2 - Fully onscreen)
    focus_on_activate = false,              -- Whether Hyprland should focus an app that requests to be focused
    font_family = 'Iosevka Nerd Font',      -- Sets the global default font used to render text
    force_default_wallpaper = 0,            -- Enforce any of the 3 default wallpapers (-1 - Random, 0/1 - Disable anime, 2 - Enable anime)
    initial_workspace_token_timeout = 10,   -- Time in seconds a window has to open on its invoked workspace before the tracking token expires
    initial_workspace_tracking = 1,         -- If enabled, windows will open on the workspace they were invoked on (0 - Disabled, 1 - Single-shot, 2 - Persistent)
    key_press_enables_dpms = true,          -- If DPMS is set to off, wake up the monitors if a key is pressed
    lockdead_screen_delay = 1000,           -- Delay in ms after which the lockdead screen will appear
    middle_click_paste = true,              -- Whether to enable middle-click-paste
    mouse_move_enables_dpms = false,        -- If DPMS is set to off, wake up the monitors if the mouse moves
    mouse_move_focuses_monitor = true,      -- Whether mouse moving into a different monitor should focus it
    name_vk_after_proc = true,              -- Whether to name virtual keyboards after the processes that create them
    on_focus_under_fullscreen = 2,          -- Decide whether a tiled window requested to focus should replace, stay behind or disable the fullscreen state (0 - Ignore, 1 - Takes over, 2 - Unfullscreen)
    render_unfocused_fps = 15,              -- Maximum limit for render_unfocused windows' FPS in the background
    screencopy_force_8b = true,             -- Forces 8 bit screencopy
    session_lock_blur = false,              -- Enables blur for lock screen (requires session_lock_xray)
    session_lock_xray = false,              -- Whether to keep rendering workspaces below your lock screen
    size_limits_tiled = false,              -- Whether to apply min_size and max_size rules to tiled windows
    swallow_exception_regex = '',           -- The title regex to be used for windows that should not be swallowed
    swallow_regex = 'kitty',                -- The class regex to be used for windows that should be swallowed
    vrr = 2                                 -- Controls the VRR (Adaptive Sync) of your monitors (0 - Off, 1 - On, 2 - Fullscreen only, 3 - Fullscreen with video/game content)
  }
})
-- ===================================================================>
--  [Config] Layers:
-- ===================================================================>
config({
  layers = {
    layers_hog_keyboard_focus = true -- Whether keyboard-interactive layers keep their focus on mouse move
  }
})
-- ===================================================================>
--  [Config] Layout:
-- ===================================================================>
config({
  layout = {
    single_window_aspect_ratio = { 0, 0 },     -- Whenever only a single window is shown on a screen, add padding so that it conforms to the specified aspect ratio
    single_window_aspect_ratio_tolerance = 0.1 -- Sets a tolerance for single_window_aspect_ratio
  }
})
-- ===================================================================>
--  [Config] Binds:
-- ===================================================================>
config({
  binds = {
    allow_pin_fullscreen = true,              -- Whether to allow fullscreen to pinned windows, and restore their pinned status afterwards
    allow_workspace_cycles = true,            -- Whether workspaces don't forget their previous workspace, allowing cycles
    disable_keybind_grabbing = false,         -- Whether to prevent apps (e.g. VMs) from disabling keybinds
    drag_threshold = 0,                       -- Movement threshold in pixels for window dragging (0 means disabled)
    focus_preferred_method = 0,               -- Preferred focus finding method (0 - Most recent active, 1 - Longer shared edges)
    hide_special_on_workspace_change = true,  -- Whether changing the active workspace hides the special workspace
    ignore_group_lock = false,                -- Whether dispatchers will ignore lock per group
    movefocus_cycles_fullscreen = false,      -- Whether directional focus cycles fullscreen windows instead of moving in a direction
    movefocus_cycles_groupfirst = false,      -- Whether directional focus cycles windows in groups first before moving to other windows
    pass_mouse_when_bound = false,            -- Whether to pass mouse events to apps when a keybind is triggered
    scroll_event_delay = 300,                 -- Milliseconds to wait after a scroll event to allow passing another one for binds
    window_direction_monitor_fallback = true, -- Whether directional window/focus moves fallback to the next monitor in that direction
    workspace_back_and_forth = true,          -- Whether switching to the currently focused workspace switches to the previous workspace instead
    workspace_center_on = 1                   -- Whether switching workspaces centers cursor on workspace (0) or last active window (1)
  }
})
-- ===================================================================>
--  [Config] XWayland:
-- ===================================================================>
config({
  xwayland = {
    enabled = true,                -- Allow running applications using X11
    create_abstract_socket = true, -- Create the abstract Unix domain socket for Xwayland connections (prevents MITM hijacking)
    force_zero_scaling = true,     -- Forces a scale of 1 on Xwayland windows on scaled displays (prevents blur)
    use_nearest_neighbor = false   -- Uses nearest neighbor filtering (false = smooth/blurry, true = jagged/pixelated)
  }
})
-- ===================================================================>
--  [Config] OpenGL:
-- ===================================================================>
config({
  opengl = {
    nvidia_anti_flicker = false -- Only needed on NVIDIA GPUs
  }
})
-- ===================================================================>
--  [Config] Render:
-- ===================================================================>
config({
  render = {
    async_commit = true,               -- Send DRM commits asynchronously when possible, reducing hw cursor latency
    cm_auto_hdr = 1,                   -- Auto-switch to HDR in fullscreen when needed (0 - disabled, 1 - switch to hdr, 2 - switch to hdredid)
    cm_enabled = true,                 -- Whether the color management pipeline should be enabled or not
    cm_sdr_eotf = 'default',           -- Default transfer function for displaying SDR apps
    ctm_animation = 2,                 -- Enable fade animation for CTM changes (2 = auto, which disables on NVIDIA)
    commit_timing_enabled = true,      -- Enable commit timing proto
    direct_scanout = 2,                -- Enables direct scanout (0 - disabled, 1 - enabled, 2 - auto for games). Keep 0 on NVIDIA for stability
    expand_undersized_textures = true, -- Whether to expand undersized textures along the edge, or stretch the entire texture
    fp16_sdr_tf = 0,                   -- Internal workbuffer transfer function for fp16 in SDR mode (0 - monitor, 1 - linear)
    icc_vcgt_enabled = true,           -- Enable sending VCGT ramps to KMS with ICC profiles
    keep_unmodified_copy = 2,          -- Keep unmodified SDR frame copy for screensharing (0 - disabled, 1 - enabled, 2 - auto)
    new_render_scheduling = true,      -- Automatically uses triple buffering when needed (smooth frame pacing on RX 9070)
    not_shown_fifo_lock = 0,           -- Control fifo locking for not shown surfaces
    non_shader_cm = 2,                 -- Enable CM without shader (0 - disable, 1 - possible, 2 - DS/passthrough, 3 - disable/ignore)
    non_shader_cm_interop = 2,         -- 0 - disable external ctm in fullscreen, 1 - enable, 2 - disable for photo/video/game
    send_content_type = true,          -- Report content type to allow monitor profile autoswitch
    use_fp16 = 2,                      -- Use FP16 buffers internally (0 - disabled, 1 - enabled, 2 - enabled in HDR mode)
    use_shader_blur_blend = false,     -- Use experimental blurred bg blending
    xp_mode = false                    -- Disables back buffer and bottom layer rendering
  }
})
-- ===================================================================>
--  [Config] Cursor:
-- ===================================================================>
config({
  cursor = {
    default_monitor = 'HDMI-A-1',            -- The name of a default monitor for the cursor to be set to on startup
    enable_hyprcursor = false,               -- Whether to enable hyprcursor support
    hide_on_key_press = false,               -- Hides the cursor when you press any key until the mouse is moved
    hide_on_tablet = false,                  -- Hides the cursor when the last input was a tablet input
    hide_on_touch = true,                    -- Hides the cursor when the last input was a touch input
    hotspot_padding = 0,                     -- The padding, in logical px, between screen edges and the cursor
    inactive_timeout = 0,                    -- In seconds, after how many seconds of cursor's inactivity to hide it (0 for never)
    invisible = false,                       -- Don't render cursors
    min_refresh_rate = 24,                   -- Minimum refresh rate for cursor movement when no_break_fs_vrr is active
    no_break_fs_vrr = 2,                     -- Disables scheduling new frames on cursor movement for fullscreen apps with VRR (0 - disabled, 1 - enabled, 2 - auto for games)
    no_hardware_cursors = 2,                 -- Disables hardware cursors (0 - use hw if possible, 1 - disable, 2 - auto disable on tear)
    no_warps = false,                        -- If true, will not warp the cursor in many cases
    persistent_warps = true,                 -- Cursor returns to its last position relative to that window, rather than center
    sync_gsettings_theme = true,             -- Sync XCursor theme with GSettings for GTK clients
    use_cpu_buffer = 0,                      -- Makes HW cursors use a CPU buffer, required on NVIDIA (0 - disabled for AMD RX 9070)
    warp_back_after_non_mouse_input = false, -- Warp the cursor back to where it was after using a non-mouse input
    warp_on_change_workspace = 1,            -- Move the cursor to the last focused window after changing the workspace (0 - disabled, 1 - enabled, 2 - force)
    warp_on_monitor_change = 1,              -- Move the cursor to the last focused window when focusing a different monitor
    warp_on_toggle_special = 1,              -- Move the cursor to the last focused window when toggling a special workspace
    zoom_detached_camera = false,            -- Detach the camera from the mouse when zoomed in
    zoom_disable_aa = false,                 -- Disable antialiasing when zooming
    zoom_factor = 1.0,                       -- The factor to zoom by around the cursor
    zoom_rigid = true                        -- Whether the zoom should follow the cursor rigidly
  }
})
-- ===================================================================>
--  [Config] Ecosystem:
-- ===================================================================>
config({
  ecosystem = {
    enforce_permissions = true, -- Whether to enable permission control
    no_donation_nag = true,     -- Disable the popup that shows up twice a year encouraging to donate
    no_update_news = true       -- Disable the popup that shows up when you update Hyprland to a new version
  }
})
-- ===================================================================>
--  [Config] Quirks:
-- ===================================================================>
config({
  quirks = {
    prefer_hdr = 0,                    -- Report HDR mode as preferred (0 - disabled, 1 - always, 2 - gamescope only)
    skip_non_kms_dmabuf_formats = true -- Do not report dmabuf formats which cannot be imported into KMS (fixes black screens)
  }
})
-- ===================================================================>
--  [Config] Input Capture:
-- ===================================================================>
config({
  input_capture = {
    capture_modifiers = false, -- If enabled, modifiers are also captured and sent to the program
    enforce_barriers = true    -- If enabled, throw a Wayland error when an invalid barrier is received
  }
})
-- ===================================================================>
--  [Overrides] Hostname Specific:
-- ===================================================================>
if utils.get_hostname() == 'spectre' then
  -- Step down heavy GPU decoration effects for Skylake iGPU & battery life
  config({
    decoration = {
      blur = {
        passes = 1, -- Single kawase pass for lower HD 520 power draw
        size = 5    -- Smaller blur radius matching single pass
      },
      shadow = {
        range = 12 -- Lighter shadow range on laptop display
      },
      glow = {
        range = 8 -- Lighter inner glow range on laptop display
      },
      motion_blur = {
        enabled = false -- Disable 15-sample motion blur on iGPU
      },
      wobble = {
        enabled = false -- Disable mesh deformation on move/resize
      }
    },
    cursor = {
      default_monitor = 'eDP-1' -- Built-in laptop panel
    }
  })
end
-- ===================================================================>
