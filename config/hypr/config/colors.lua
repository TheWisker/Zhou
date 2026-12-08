-- ====================================================>

--   ██████╗ ██████╗ ██╗      ██████╗ ██████╗ ███████╗
--  ██╔════╝██╔═══██╗██║     ██╔═══██╗██╔══██╗██╔════╝
--  ██║     ██║   ██║██║     ██║   ██║██████╔╝███████╗
--  ██║     ██║   ██║██║     ██║   ██║██╔══██╗╚════██║
--  ╚██████╗╚██████╔╝███████╗╚██████╔╝██║  ██║███████║
--   ╚═════╝ ╚═════╝ ╚══════╝ ╚═════╝ ╚═╝  ╚═╝╚══════╝

-- ====================================================>
-- ================ @author TheWisker =================>
-- =========== https://github.com/TheWisker ===========>
-- ====================================================>
--  [Module] Table:
-- ====================================================>
local this = {}
-- ====================================================>
-- [Module] Config:
-- ====================================================>
this.timeout = 3000            -- Miliseconds of debounce
this.preference = 'saturation' -- Matugen preference
-- ====================================================>
this.template_path = os.getenv("HOME") .. '/.config/matugen/out/hyprland.lua'
-- ====================================================>
--  [Imports] Lua:
-- ====================================================>
local format = string.format
-- ====================================================>
--  [Imports] Hyprland:
-- ====================================================>
local timer = hl.timer
local config = hl.config
local exec = hl.dsp.exec_cmd
local dispatch = hl.dispatch
-- ====================================================>
-- [Functions] Colors:
-- ====================================================>
--  Convert RGB to RGBA with custom alpha
-- ====================================================>
local function alpha(hex, a)
    -- Return RGBA color
    return 'rgba(' .. hex .. a .. ')'
end
-- ====================================================>
--  Refresh Hyprland colors
-- ====================================================>
function this:refresh()
    -- Source colors from template
    local status, colors = pcall(dofile, self.template_path)
    -- Check for errors
    if not status or (type(colors) ~= "table") then
        print('Error loading colors from template: ' .. tostring(colors))
        return false
    end
    self.colors = colors
    -- Shorten code
    local c = self.colors
    -- Config new colors
    return config({
        general = {
            col = {
                active_border = { colors = { alpha(c.primary, 'ff'), alpha(c.tertiary, 'ff'), alpha(c.primary, 'ff') }, angle = 45 }, -- Border color for the active window
                inactive_border = alpha(c.secondary, 'ff'),                                                                           -- Border color for inactive windows
                nogroup_border = alpha(c.secondary, 'bb'),                                                                            -- Border color for inactive windows that cannot be added to a group
                nogroup_border_active = alpha(c.secondary, 'ff')                                                                      -- Border color for the active window that cannot be added to a group
            }
        },
        decoration = {
            shadow = {
                color = alpha(c.surface_container_lowest, 'b3'),         -- Active window shadow’s color
                color_inactive = alpha(c.surface_container_lowest, '4d') -- Inactive window shadow’s color
            },
            glow = {
                color = alpha(c.primary, '99'),          -- Active window glow’s color
                color_inactive = alpha(c.tertiary, '8d') -- Inactive window glow’s color
            }
        },
        group = {
            col = {
                border_active = alpha(c.error, 'ff'),                                                                                        -- Active group border color
                border_inactive = alpha(c.error, 'ff'),                                                                                      -- Inactive group border color
                border_locked_active = { colors = { alpha(c.primary, 'ff'), alpha(c.tertiary, 'ff'), alpha(c.primary, 'ff') }, angle = 45 }, -- Active locked group border color
                border_locked_inactive = alpha(c.secondary, 'ff')                                                                            -- Inactive locked group border color
            },
            groupbar = {
                text_color = alpha(c.on_primary_container, 'ff'),                  -- Color for window titles in the groupbar
                text_color_inactive = alpha(c.on_secondary_container, 'ff'),       -- Color for inactive windows’ titles in the groupbar (if unset, defaults to text_color)
                text_color_locked_active = alpha(c.on_primary_container, 'ff'),    -- Color for the active window’s title in a locked group (if unset, defaults to text_color)
                text_color_locked_inactive = alpha(c.on_tertiary_container, 'ff'), -- Color for inactive windows’ titles in locked groups (if unset, defaults to text_color_inactive)
                col = {
                    active = alpha(c.primary_container, 'ff'),                     -- Active group bar background color
                    inactive = alpha(c.secondary_container, 'ff'),                 -- Inactive group bar background color
                    locked_active = alpha(c.primary_container, 'ff'),              -- Active locked group bar background color
                    locked_inactive = alpha(c.tertiary_container, 'ff')            -- Inactive locked group bar background color
                }
            }
        },
        misc = {
            col = {
                splash = alpha(c.primary, 'ff') -- Changes the color of the splash text
            }
        }
    })
end
-- ====================================================>
--  Update the color palette based on a wallpaper
-- ====================================================>
function this:update(w, immediate)
    -- Cancel the existing timer if called again within timeout
    if self._update_timer then
        self._update_timer:set_enabled(false)
        self._update_timer = nil
    end
    local cmd = format(
        [[cd ~/.config/matugen && matugen --quiet --source-color-index 0 -m dark -r lanczos3 --prefer %s image '%s']],
        self.preference, w
    )
    -- On startup, dispatch immediately instead of relying on hl.timer
    if immediate then
        return dispatch(exec(cmd))
    end
    -- Create a new oneshot timer for interactive debounce
    self._update_timer = timer(function()
        dispatch(exec(cmd))
        -- Clean up timer reference once executed
        self._update_timer = nil
    end, { timeout = self.timeout, type = 'oneshot' })
    -- Start the timer
    self._update_timer:set_enabled(true)
end
-- ====================================================>
return this
-- ====================================================>
