-- =========================================================>

--   ▀▀▀██ █ █ █▀█ █ █ ▀ █▀▀   █▀█ █ █ █▀▀ █▀▀ █▀█ █▄█ █▀▀
--   ▄█▀▀  █▀█ █ █ █ █   ▀▀█   █▀█ █▄█ █▀▀ ▀▀█ █ █ █ █ █▀▀
--   ▀▀▀▀▀ ▀ ▀ ▀▀▀ ▀▀▀   ▀▀▀   ▀ ▀ ▀ ▀ ▀▀▀ ▀▀▀ ▀▀▀ ▀ ▀ ▀▀▀

-- =========================================================>
-- =================== @author TheWisker ===================>
-- ============== https://github.com/TheWisker =============>
-- =========================================================>
--  [Imports] Lua:
-- =========================================================>
local require = require
-- =========================================================>
--  [Imports] Config:
-- =========================================================>
require('config.permissions')
require('config.environment')
require('config.workspaces')
require('config.events')
require('config.monitors')
require('config.settings')
require('config.animations')
require('config.rules')
require('config.keybinds')
local colors = require('config.colors')
local f = io.open(colors.template_path, 'r')
if f then
    f:close()
    colors:refresh()
end
-- =========================================================>
