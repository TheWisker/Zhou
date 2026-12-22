-- ===========================================>

--  ██████╗ ██╗   ██╗██╗     ███████╗███████╗
--  ██╔══██╗██║   ██║██║     ██╔════╝██╔════╝
--  ██████╔╝██║   ██║██║     █████╗  ███████╗
--  ██╔══██╗██║   ██║██║     ██╔══╝  ╚════██║
--  ██║  ██║╚██████╔╝███████╗███████╗███████║
--  ╚═╝  ╚═╝ ╚═════╝ ╚══════╝╚══════╝╚══════╝

-- ===========================================>
-- ============ @author TheWisker ============>
-- ======= https://github.com/TheWisker ======>
-- ===========================================>


local rule = hl.window_rule
local layer_rule = hl.layer_rule
-- ====================================================>
--  Dialogs & Pop-ups
-- ====================================================>
rule({
    name = 'dialogs_and_popups',
    match = { title = '^(pop-up|dialog|utility)$' },
    float = true,
    center = true
})
-- ====================================================>
--  FileRoller (Archive Manager)
-- ====================================================>
rule({
    name = 'fileroller',
    match = { class = 'org.gnome.FileRoller' },
    size = { '800', '600' },
    float = true,
    center = true
})

-- ====================================================>
--  Blueman (Bluetooth Manager)
-- ====================================================>
rule({
    name = 'blueman',
    match = { class = 'blueman-manager' },
    size = { '800', '600' },
    float = true,
    center = true
})

-- ====================================================>
--  Pavucontrol (Volume Control)
-- ====================================================>
rule({
    name = 'pavucontrol',
    match = { class = '^(pavucontrol|org\\.pulseaudio\\.pavucontrol)$' },
    size = { '800', '600' },
    float = true,
    center = true
})
-- ====================================================>
--  CopyQ (Clipboard Manager)
-- ====================================================>
rule({
    name = 'copyq',
    match = { class = '^(copyq|com\\.github\\.hluk\\.copyq)$' },
    size = { '800', '600' },
    float = true,
    center = true
})
-- ====================================================>
--  Impala (Wi-Fi TUI)
-- ====================================================>
rule({
    name = 'impala',
    match = { class = 'impala', title = 'impala' },
    size = { '800', '600' },
    float = true,
    center = true
})
-- ====================================================>
--  Qalculate (Calculator)
-- ====================================================>
rule({
    name = 'qalculate',
    match = { class = 'qalculate-gtk' },
    size = { '600', '500' },
    float = true,
    center = true
})
-- ====================================================>
--  Hyprland Preview Share Picker
-- ====================================================>
rule({
    name = 'share_picker',
    match = { class = 'hyprland-preview-share-picker' },
    float = true,
    center = true
})
-- ====================================================>
--  Satty (Screenshot Annotator)
-- ====================================================>
rule({
    name = 'satty',
    match = { class = 'com.gabm.satty' },
    opacity = '1.0 override 1.0 override 1.0 override'
})
-- ====================================================>
--  Picture-in-Picture (Floating Pinned Video)
-- ====================================================>
rule({
    name = 'pip',
    match = { title = 'Picture-in-Picture' },
    float = true,
    pin = true
})
-- ====================================================>
--  Polkit (Authentication Agent)
-- ====================================================>
rule({
    name = 'polkit',
    match = { class = '^(polkit-gnome-authentication-agent-1|hyprpolkitagent)$' },
    float = true,
    center = true,
    opacity = '1.0 override 1.0 override'
})
-- ====================================================>
--  Steam (Auxiliary Windows)
-- ====================================================>
rule({
    name = 'steam_aux',
    match = { class = 'steam', title = '^(Friends List|Steam Settings)$' },
    float = true,
    center = true
})
-- ====================================================>
--  Games & Gamescope (Static Class Match)
-- ====================================================>
rule({
    name = 'games_static',
    match = { class = '^(steam_app_.*|gamescope|.*\\.exe)$' },
    fullscreen = true,
    opacity = '1.0 override 1.0 override 1.0 override',
    no_blur = true,
    idle_inhibit = 'fullscreen'
})
-- ====================================================>
--  Games (Dynamic Tag from Gamespark)
-- ====================================================>
rule({
    name = 'games_tagged',
    match = { tag = 'game*' },
    opacity = '1.0 override 1.0 override 1.0 override',
    no_blur = true,
    idle_inhibit = 'fullscreen'
})
-- ====================================================>
--  Rofi (Launcher Layer)
-- ====================================================>
layer_rule({
    name = 'rofi_layer',
    match = { namespace = '^rofi$' },
    blur = true,
    dim_around = true,
    ignore_alpha = 0.2,
    animation = 'popin 82%'
})
-- ====================================================>
--  Dunst (Notification Layer)
-- ====================================================>
layer_rule({
    name = 'dunst_layer',
    match = { namespace = '^notifications$' },
    blur = true,
    ignore_alpha = 0.2
})
-- ====================================================>
--  Ironbar (Bar & Overlay Layers)
-- ====================================================>
layer_rule({
    name = 'ironbar_layer',
    match = { namespace = '^ironbar.*' },
    blur = true,
    blur_popups = true,
    ignore_alpha = 0.2
})