-- ======================================================>

--  ███████╗██╗   ██╗███████╗███╗   ██╗████████╗███████╗
--  ██╔════╝██║   ██║██╔════╝████╗  ██║╚══██╔══╝██╔════╝
--  █████╗  ██║   ██║█████╗  ██╔██╗ ██║   ██║   ███████╗
--  ██╔══╝  ╚██╗ ██╔╝██╔══╝  ██║╚██╗██║   ██║   ╚════██║
--  ███████╗ ╚████╔╝ ███████╗██║ ╚████║   ██║   ███████║
--  ╚══════╝  ╚═══╝  ╚══════╝╚═╝  ╚═══╝   ╚═╝   ╚══════╝

-- ======================================================>
-- ================= @author TheWisker ==================>
-- ============ https://github.com/TheWisker ============>
-- ======================================================>
--  [Imports] Hyprland:
-- ======================================================>
local on = hl.on
-- ======================================================>
local exec = hl.dsp.exec_cmd
local dispatch = hl.dispatch
-- ======================================================>
--  [Imports] Wallpaper:
-- ======================================================>
local session = require('config.session')
local wallpaper = require('config.wallpaper')
-- ======================================================>
--  [Event] Hyprland Start:
-- ======================================================>
on('hyprland.start', function()
    dispatch(exec('dbus-update-activation-environment --systemd --all')) -- Sync Hyprland env to D-Bus/systemd
    dispatch(exec('hyprpm reload -n'))   -- Ensure plugins are loaded
    dispatch(exec('hypridle'))           -- Idle daemon
    dispatch(exec('sleep 2 && failsafe-check')) -- Report Btrfs boot rollback if any
    dispatch(exec('systemctl --user start autostart.target'))
    dispatch(exec('systemctl --user start hyprpolkitagent.service'))
    dispatch(exec('awww-daemon --no-cache')) -- Wallpaper daemon (skip stale cache)
    wallpaper:random(true)                   -- Set random wallpaper & immediate matugen update
    dispatch(exec('ironbar'))            -- Desktop bar
    dispatch(exec('hyprsunset'))         -- Nightlight filter
    dispatch(exec('copyq --start-server')) -- Clipboard history
    dispatch(exec(session.code_restore)) -- Restore session with prompt
end)
-- ======================================================>
--  [Event] Hyprland Stop:
-- ======================================================>
on('hyprland.shutdown', function()
    dispatch(exec('systemctl --user stop autostart.target'))
    dispatch(exec('awww kill'))                      -- Wallpaper daemon
    dispatch(exec('hyprflow save ' .. session.name)) -- Save session
end)
-- ======================================================>
