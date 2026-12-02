local function getHostname()
        local f = io.popen "hostnamectl hostname"
        if f == nil then return "" end
        local hostname = f:read "l"
        f:close ()
        return hostname
end

---@param hex string
local function rgb(hex)
        return "rgb("..string.sub (string.lower (hex), 2)..")"
end

---@param dir string
---@return table
local function ls(dir)
        local i, t, popen = 0, {}, io.popen
        local pfile = popen ("ls -a '"..dir.."'") ---@cast pfile file*
        for filename in pfile:lines () do
                i    = i + 1
                t[i] = filename
        end
        pfile:close ()
        table.remove (t, 1)
        table.remove (t, 1)
        return t
end

local function getScreen()
        local screen = hl.get_active_monitor ()
        hl.notification.create { text = screen, timeout = 2000, color = "rgb(89dceb)", font_size = 12 } ---@diagnostic disable-line: assign-type-mismatch
end

--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
return {
        bind        = bind,
        getHostname = getHostname,
        rgb         = rgb,
        ls          = ls,
        getScreen   = getScreen,
}
