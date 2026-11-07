local bind = hl.bind
local dsp  = hl.dsp

require "utils.functional" ()

---- KEYMAPS -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

local modifiers = {
        C = "CONTROL",
        A = "ALT",
        M = "ALT",
        S = "SHIFT",
        D = "SUPER",
}

local function parseKeys(keys)
        local body = keys:match "^<(.+)>$"
        if not body then return keys end
        local parsed = {}
        local key
        for part in body:gmatch "[^-]+" do
                local modifier = modifiers[part]
                if modifier then
                        table.insert (parsed, modifier)
                elseif not key then
                        key = part
                else
                        error ("multiple keys in bind: "..keys)
                end
        end
        assert (key, "missing key in bind: "..keys)
        table.insert (parsed, key)
        return table.concat (parsed, " + ")
end

---@class MyConfig.Keymap
---@field [1] string
---@field [2] function | HL.Dispatcher
---@field [3] HL.BindOptions
---@param keymap MyConfig.Keymap
local function keymapq(keymap)
        return bind (parseKeys (keymap[1]), keymap[2], keymap[3] or {})
end

---@return fun(km: MyConfig.Keymap)
local function kmq()
        local function step(acc)
                return function(km)
                        when (km == nil) (acc)
                        keymapq (km)
                        return step (fold { acc, km })
                end
        end
        return step {}
end

---- EXEC ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

local function run(cmd)
        return function(args) return dsp.exec_cmd (cmd.." "..args) end
end

local function script(bin)
        return function(path)
                return function(ext)
                        return function(scr)
                                return function(args)
                                        return dsp.exec_cmd (bin..
                                                " "..path..scr.."."..(ext or "").." "..(args or ""))
                                end
                        end
                end
        end
end


--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
local M = {}
--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

M.exec    = { run = run, script = script }
M.keymaps = { kmq = kmq "", keymapq = keymapq } ---@diagnostic disable-line: redundant-parameter
setmetatable (M, {
        __call = function(self)
                for _, group in pairs (self) do
                        if type (group) == "table" then
                                for key, value in pairs (group) do
                                        rawset (_G, key, value)
                                end
                        end
                end
        end,
})

--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
return M
