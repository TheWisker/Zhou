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
    opacity = { 1.0, 1.0 }
})