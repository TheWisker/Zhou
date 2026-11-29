-- ===========================================>

--   ██████╗ ███████╗ █████╗ ██████╗ ███████╗
--  ██╔════╝ ██╔════╝██╔══██╗██╔══██╗██╔════╝
--  ██║  ███╗█████╗  ███████║██████╔╝███████╗
--  ██║   ██║██╔══╝  ██╔══██║██╔══██╗╚════██║
--  ╚██████╔╝███████╗██║  ██║██║  ██║███████║
--   ╚═════╝ ╚══════╝╚═╝  ╚═╝╚═╝  ╚═╝╚══════╝

-- ===========================================>
-- ============ @author TheWisker ============>
-- ======= https://github.com/TheWisker ======>
-- ===========================================>
--  [Module] Table:
-- ===========================================>
local this = {}
-- ===========================================>
-- [Functions] Gears:
-- ===========================================>
--  Get the hostname of current machine
-- ===========================================>
function this.get_hostname()
    -- Get hostname file for reading
    local file = io.open('/etc/hostname', 'r')
    -- Check if we got the hostname file
    if not file then return 'UNKNOWN' end
    -- Read the first line of the hostname file
    local host = file:read('*l')
    file:close()
    return host
end
-- ===========================================>
--  Create bidirectional cyclical table
-- ===========================================>
function this.bicyclical(o)
    local t = {}
    for i = 1, #o do
        local val = o[i]
        t[i] = val
        t[val] = i
    end
    setmetatable(t, {
        __index = function(self, key)
            if (type(key) == 'number') then
                local n = #self
                if (n == 0) then return nil end
                local wrapped_key = ((key - 1) % n) + 1
                return rawget(self, wrapped_key)
            end
        end
    })
    return t
end
-- ===========================================>
return this
-- ===========================================>
