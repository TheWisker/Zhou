-- ============================================================================>

--  ██╗    ██╗ █████╗ ██╗     ██╗     ██████╗  █████╗ ██████╗ ███████╗██████╗
--  ██║    ██║██╔══██╗██║     ██║     ██╔══██╗██╔══██╗██╔══██╗██╔════╝██╔══██╗
--  ██║ █╗ ██║███████║██║     ██║     ██████╔╝███████║██████╔╝█████╗  ██████╔╝
--  ██║███╗██║██╔══██║██║     ██║     ██╔═══╝ ██╔══██║██╔═══╝ ██╔══╝  ██╔══██╗
--  ╚███╔███╔╝██║  ██║███████╗███████╗██║     ██║  ██║██║     ███████╗██║  ██║
--   ╚══╝╚══╝ ╚═╝  ╚═╝╚══════╝╚══════╝╚═╝     ╚═╝  ╚═╝╚═╝     ╚══════╝╚═╝  ╚═╝

-- ============================================================================>
-- ============================ @author TheWisker =============================>
-- ======================= https://github.com/TheWisker =======================>
-- ============================================================================>
--  [Module] Table:
-- ============================================================================>
local this = {}
-- ============================================================================>
-- [Module] Config:
-- ============================================================================>
this.fps = 60                                -- AWWW animation fps
this.animation_duration = 1                  -- AWWW animation duration
-- ============================================================================>
this.slideshow = false                        -- Whether to enable slideshow mode
this.slideshow_timeout = 1800000             -- Seconds between wallpapers in slideshow mode
-- ============================================================================>
this.transitions = {                         -- Transitions to use for each mode
    random = 'any',                          -- Growing circle with random center
    next = 'wave --transition-angle 45',     -- Wavy sweep starting from angle
    previous = 'wave --transition-angle 225' -- Wavy sweep starting from angle
}
-- ============================================================================>
this.wallpaper_dir = '/usr/share/wallpapers' -- Wallpaper folder to use
-- ============================================================================>
--  [Imports] Lua:
-- ============================================================================>
local popen = io.popen
local random = math.random
local insert = table.insert
local format = string.format
-- ============================================================================>
--  [Imports] Hyprland:
-- ============================================================================>
local timer = hl.timer
local exec = hl.dsp.exec_cmd
local dispatch = hl.dispatch
-- ============================================================================>
--  [Imports] Colors:
-- ============================================================================>
local colors = require('config.colors')
-- ============================================================================>
--  [Module] State:
-- ============================================================================>
this.index = 1
this.wallpapers = {}
-- ============================================================================>
this.timer = timer(function()
    -- If slideshow is disabled force pause
    if not this.slideshow then return this:pause() end
    -- Set random wallpaper
    return this:random()
end, { timeout = this.slideshow_timeout, type = 'repeat' })
-- ============================================================================>
this.mutex = -this.animation_duration
-- ============================================================================>
-- [Functions] Wallpaper:
-- ============================================================================>
--  Set wallpaper dispatcher
-- ============================================================================>
function this:set(w, t, immediate)
    -- Default value
    t = t or 'random'
    -- Create the command (wait briefly for awww-daemon socket on startup)
    local cmd = format(
        'i=0; while [ $i -lt 40 ] && ! awww query >/dev/null 2>&1; do sleep 0.05; i=$((i+1)); done; awww img \'%s/%s\' --resize fit --filter Lanczos3 --transition-type %s --transition-step 90 --transition-fps %d --transition-duration %d',
        self.wallpaper_dir, w, self.transitions[t], self.fps, self.animation_duration
    )
    -- Execute command
    dispatch(exec(cmd))
    -- Execute color palette update
    return colors:update(self.wallpaper_dir .. '/' .. w, immediate)
end
-- ============================================================================>
--  Set a random image as wallpaper
-- ============================================================================>
function this:random(immediate)
    if #self.wallpapers == 0 then return end
    self.index = random(1, #self.wallpapers)
    -- Dispatch setting the wallpaper
    self:set(self.wallpapers[self.index], 'random', immediate)
end
-- ============================================================================>
--  Set next image in queue as wallpaper
-- ============================================================================>
function this:next()
    if #self.wallpapers == 0 then return end
    -- Circular arithmetic for increasing index
    self.index = (self.index % #self.wallpapers) + 1
    -- Dispatch setting the wallpaper
    self:set(self.wallpapers[self.index], 'next')
end
-- ============================================================================>
--  Set previous image in queue as wallpaper
-- ============================================================================>
function this:previous()
    if #self.wallpapers == 0 then return end
    -- Circular arithmetic for decreasing index
    self.index = ((self.index - 2 + #self.wallpapers) % #self.wallpapers) + 1
    -- Dispatch setting the wallpaper
    self:set(self.wallpapers[self.index], 'previous')
end
-- ============================================================================>
--  Start intervalic timer for wallpaper slideshow
-- ============================================================================>
function this:start()
    self.slideshow = true
    self.timer:set_enabled(true)
end
-- ============================================================================>
--  Pause intervalic timer for wallpaper slideshow
-- ============================================================================>
function this:pause()
    self.slideshow = false
    self.timer:set_enabled(false)
end
-- ============================================================================>
--  [Sequential] Wallpaper:
-- ============================================================================>
--  Set random seed
-- ============================================================================>
math.randomseed(os.time())
-- ============================================================================>
--  Populate the wallpaper queue (synchronously)
-- ============================================================================>
local cmd = format(
    [[find -L '%s' -maxdepth 1 -type f | command grep -iE '\.(jpg|jpeg|png|webp|gif)$' | awk -F/ '{print$NF}' | sort]],
    this.wallpaper_dir
)
-- ============================================================================>
local sh = popen(cmd)
-- ============================================================================>
if sh then
    for wallpaper in sh:lines() do
        insert(this.wallpapers, wallpaper)
    end
    sh:close()
end
-- ============================================================================>
--  Sync timer state with slideshow state
-- ============================================================================>
this.timer:set_enabled(this.slideshow)
-- ============================================================================>
return this
-- ============================================================================>
