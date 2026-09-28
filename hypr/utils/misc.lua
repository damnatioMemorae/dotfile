local dsp = hl.dsp

local function vertical(x)
        return dsp.window.resize { x = x, y = 0, relative = true }
end

local function horizontal(y)
        return dsp.window.resize { x = 0, y = y, relative = true }
end

--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
local M = {}
--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

M.resize = { vert = vertical, hor = horizontal }
setmetatable(M, {
        __call = function(self)
                for _, group in pairs(self) do
                        if type(group) == "table" then
                                for key, value in pairs(group) do
                                        rawset(_G, key, value)
                                end
                        end
                end
        end,
})

--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
return M
