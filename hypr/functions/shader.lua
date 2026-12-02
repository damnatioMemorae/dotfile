---@param shader string
local function toggle(shader)
        local cur = hl.get_config "decoration.screen_shader"
        case (cur) {
                [""] = function()
                        hl.config { decoration = { screen_shader = "~/.config/hypr/shaders/"..shader } }
                        hl.exec_cmd (("notify-send Shader %s -t 1000")
                                :format (hl.get_config "decoration.screen_shader":match "[^/]+$"))
                end,
                _    = function()
                        hl.config { decoration = { screen_shader = "" } }
                        hl.exec_cmd "notify-send Shader NONE -t 1000"
                end }
end

--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
return { toggle = toggle }
