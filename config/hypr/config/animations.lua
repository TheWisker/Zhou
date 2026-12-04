-- ==========================================================================>

--   █████╗ ███╗   ██╗██╗███╗   ███╗ █████╗ ████████╗██╗ ██████╗ ███╗   ██╗███████╗
--  ██╔══██╗████╗  ██║██║████╗ ████║██╔══██╗╚══██╔══╝██║██╔═══██╗████╗  ██║██╔════╝
--  ███████║██╔██╗ ██║██║██╔████╔██║███████║   ██║   ██║██║   ██║██╔██╗ ██║███████╗
--  ██╔══██║██║╚██╗██║██║██║╚██╔╝██║██╔══██║   ██║   ██║██║   ██║██║╚██╗██║╚════██║
--  ██║  ██║██║ ╚████║██║██║ ╚═╝ ██║██║  ██║   ██║   ██║╚██████╔╝██║ ╚████║███████║
--  ╚═╝  ╚═╝╚═╝  ╚═══╝╚═╝╚═╝     ╚═╝╚═╝  ╚═╝   ╚═╝   ╚═╝ ╚═════╝ ╚═╝  ╚═══╝╚══════╝

-- ==========================================================================>
-- ============================ @author TheWisker ===========================>
-- ======================= https://github.com/TheWisker =====================>
-- ==========================================================================>
--  [Imports] Hyprland:
-- ==========================================================================>
local curve = hl.curve
local animation = hl.animation
-- ==========================================================================>
--  [Config] Bezier Curves:
-- ==========================================================================>
--  > fluent: Fast start with zero overshoot (avoids fighting wobble)
--  > pop: Subtle 3% overshoot for tactile window opening
--  > glide: Smooth deceleration for workspace transitions
-- ==========================================================================>
curve('fluent', {
  type = 'bezier',
  points = { { 0.05, 0.9 }, { 0.1, 1.0 } }
})

curve('pop', {
  type = 'bezier',
  points = { { 0.12, 0.95 }, { 0.24, 1.03 } }
})

curve('glide', {
  type = 'bezier',
  points = { { 0.22, 1.0 }, { 0.36, 1.0 } }
})
-- ==========================================================================>
--  [Config] Window Animations:
-- ==========================================================================>
animation({
  leaf = 'windowsIn',
  enabled = true,
  speed = 4,
  bezier = 'pop',
  style = 'popin 82%'
})

animation({
  leaf = 'windowsOut',
  enabled = true,
  speed = 3,
  bezier = 'fluent',
  style = 'popin 85%'
})

animation({
  leaf = 'windowsMove',
  enabled = true,
  speed = 4,
  bezier = 'fluent'
})
-- ==========================================================================>
--  [Config] Layer & Fade Animations:
-- ==========================================================================>
animation({
  leaf = 'layers',
  enabled = true,
  speed = 3,
  bezier = 'fluent',
  style = 'fade'
})

animation({
  leaf = 'fade',
  enabled = true,
  speed = 3,
  bezier = 'fluent'
})
-- ==========================================================================>
--  [Config] Workspace Animations:
-- ==========================================================================>
animation({
  leaf = 'workspaces',
  enabled = true,
  speed = 4,
  bezier = 'glide',
  style = 'slidefade 40%'
})

animation({
  leaf = 'specialWorkspace',
  enabled = true,
  speed = 4,
  bezier = 'glide',
  style = 'slidefadevert 35%'
})
-- ==========================================================================>
--  [Config] Border Animations:
-- ==========================================================================>
animation({
  leaf = 'border',
  enabled = true,
  speed = 5,
  bezier = 'fluent'
})

animation({
  leaf = 'borderangle',
  enabled = false
})
-- ==========================================================================>
