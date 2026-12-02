local X = require "utils.luq".matching.pattern
local T = require "utils.luq".applicator.thunk

local bind = hl.bind
local dsp  = hl.dsp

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
        return bind (parseKeys (keymap[1]), case (keymap[2]) {
                             [X.strq] = T (hl.exec_cmd),
                             _        = id }, keymap[3] or {})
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

---- ANIMATIONS ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------
local function anim(curves)
        return function(animations)
                if type (curves) == "table" then
                        for _, curve in ipairs (curves) do
                                hl.curve (curve[1], curve[2])
                        end
                end
                for _, animation in ipairs (animations) do
                        hl.animation {
                                leaf    = animation[1] or nil,
                                enabled = animation[2] or nil,
                                speed   = animation[3] or nil,
                                bezier  = animation[4] or nil,
                                style   = animation[5] or nil }
                end
        end
end

---- MODULES -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
---@param modname string
---@return any ...
local function safeReq(modname)
        local success, errmsg = pcall (require, modname)
        if success then return end
        local msg = ("Error loading `%s`: %s"):format (modname, errmsg)
        hl.notification.create { text = msg, timeout = 2000, color = "rgb(89dceb)", font_size = 12 }
        return errmsg
end

---@alias ReqModname string|{ [1]: string, [2]: HL.EventName, [3]: string|string[] }
---@param dir string
---@return fun(modname: ReqModname)
local function req(dir)
        local function step(acc)
                return function(modname)
                        when (modname == nil) (acc)
                        safeReq (concat "." (dir) (modname))
                        return step (fold { acc, modname })
                end
        end
        return step {}
end

--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
local M   = {}
--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
M.anim    = { anim = anim }
M.exec    = { run = run, script = script, unpack = unpack or table.unpack }
M.keymaps = { kmq = kmq "", keymapq = keymapq } ---@diagnostic disable-line: redundant-parameter
M.modules = { req = req, safeReq = safeReq }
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
