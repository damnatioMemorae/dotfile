local dsp  = hl.dsp
local disp = hl.dispatch
local hy3  = hl.plugin.hy3

local res    = require "utils.misc".resize
local zoom   = require "functions.zoom"
local shader = require "functions.shader"

--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

local function run(cmd)
        return function(args)
                return dsp.exec_cmd(cmd .. " " .. args)
        end
end

local function script(bin)
        return function(path)
                return function(ext)
                        return function(scr)
                                return function(args)
                                        return dsp.exec_cmd(bin ..
                                                " " .. path .. scr .. "." .. (ext or "") .. " " .. (args or ""))
                                end
                        end
                end
        end
end

--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

local app = run ""
kq -- APPS
""
    { "<D-b>", app "librewolf" }
    { "<D-Return>", app "ghostty" }

local player = run "playerctl"
kq -- PLAYER
""
    { "Prior", player "position 10-", { locked = true, repeating = true } }
    { "Next", player "position 10+", { locked = true, repeating = true } }
    { "Home", player "play-pause", { locked = true } }
    { "End", player "play-pause", { locked = true } }
    { "<S-Prior>", player "previous", { locked = true } }
    { "<S-Next>", player "next", { locked = true } }

local lua = script "lua" "$HOME/.local/share/bin/lua/" "lua"
kq -- LUA
""
    { "F1", function() shader.toggle "dark.frag" end, { locked = true } }
    { "F2", lua "volumecontrol" "set Master - 5", { locked = true, repeating = true } }
    { "F3", lua "volumecontrol" "set Master + 5", { locked = true, repeating = true } }
    { "F4", lua "volumecontrol" "set Capture toggle", { locked = true } }
    { "F6", lua "brightnesscontrol" "set 5 +", { locked = true, repeating = true } }
    { "F5", lua "brightnesscontrol" "set 5 -", { locked = true, repeating = true } }
    { "F7", lua "screenshot" "s flameshot", { locked = true } }
    { "<M-F7>", lua "screenshot" "a", { locked = true } }
    { "F8", lua "screenshot" "tx", { locked = true } }
    { "F11", lua "recorder" "s", { locked = true } }
    { "<M-F11>", lua "recorder" "sa", { locked = true } }
    { "Print", lua "screenshot" "m" }
    { "<D-semicolon>", lua "kbswitch" () }
    { "<D-S-bracketright>", lua "waybar" "set right" }
    { "<D-S-bracketleft>", lua "waybar" "set bottom" }
    { "<D-p>", lua "hyprpicker" () }

local rofi = run "pkill -x rofi ||"
local path = "$HOME/.local/share/bin/"
kq -- ROFI
""
    { "<D-o>", rofi(path .. "gpu m") }
    { "<D-i>", rofi(path .. "cpu m") }
    { "<D-s>", rofi(path .. "shaders list") }
    { "<D-y>", rofi(path .. "cliphist c") }
    { "<S-Space>", rofi(path .. "rofilaunch") }
    { "<D-w>", rofi(path .. "awwwallselect") }
    { "<D-S-w>", rofi(path .. "wifimenu -o i") }
    { "<D-S-t>", rofi(path .. "themeselect") }
    { "<D-t>", rofi(path .. "swaync-client -t") }

kq -- SPECIAL WORKSPACE
""
    { "<D-Space>", dsp.workspace.toggle_special "magic" }
    { "<D-0>", dsp.window.move { workspace = "special:magic" } }
    { "<D-9>", dsp.window.move { workspace = "+0" } }
    { "<D-x>", function()
            if hl.get_workspace "special:minimized" then
                    disp(dsp.window.move { workspace = hl.get_active_workspace(), window = "tag:minimized" })
                    disp(dsp.window.clear_tags { window = "tag:minimized" })
            else
                    disp(dsp.window.tag { tag = "minimized", window = hl.get_active_window() })
                    disp(dsp.window.move { workspace = "special:minimized", follow = false })
            end
    end }

kq -- RESIZE
""
    { "<D-M-left>", res.vert(-20), { locked = true, repeating = true } }
    { "<D-M-right>", res.vert(20), { locked = true, repeating = true } }
    { "<D-M-down>", res.hor(-20), { locked = true, repeating = true } }
    { "<D-M-up>", res.hor(20), { locked = true, repeating = true } }

kq -- FOCUS WINDOW
""
    { "<D-S-h>", dsp.focus { direction = "left" } }
    { "<D-S-j>", dsp.focus { direction = "down" } }
    { "<D-S-k>", dsp.focus { direction = "up" } }
    { "<D-S-l>", dsp.focus { direction = "right" } }

kq -- FOCUS WORKSPACE
""
    { "<D-h>", dsp.focus { workspace = "-1" }, { locked = true, repeating = true } }
    { "<D-l>", dsp.focus { workspace = "+1" }, { locked = true, repeating = true } }

local function hy3WinMove(dir)
        return function()
                return hy3
                    and disp(hy3.move_window(dir))
                    or disp(dsp.window.move { direction = dir })
        end
end
kq -- HY MOVE
""
    { "<D-C-h>", hy3WinMove "left", { locked = true, repeating = true } }
    { "<D-C-k>", hy3WinMove "up", { locked = true, repeating = true } }
    { "<D-C-j>", hy3WinMove "down", { locked = true, repeating = true } }
    { "<D-C-l>", hy3WinMove "right", { locked = true, repeating = true } }

kq -- HY3 GROUPS
""
    { "<D-j>", function()
            if hy3 then return disp(hy3.make_group "v") end
    end }
    { "<D-k>", function()
            if hy3 then return disp(hy3.make_group "h") end
    end }
    { "<D-g>", function()
            return hy3
                and disp(hy3.change_group "toggletab") or
                disp(dsp.group.toggle())
    end }
    { "<D-left>", function()
            return hy3
                and disp(hy3.focus_tab { direction = "left", wrap = true })
                or disp(dsp.group.prev())
    end, { locked = true, repeating = true } }
    { "<D-right>", function()
            return hy3
                and disp(hy3.focus_tab { direction = "right", wrap = true })
                or disp(dsp.group.next())
    end, { locked = true, repeating = true } }

kq -- HY3 CLOSE
""
    { "<D-Escape>", function()
            return hy3
                and disp(hy3.kill_active())
                or disp(dsp.window.close())
    end }

kq "" { "<D-comma>", function() -- HY3 TOGGLE LAYER
        local window = hl.get_active_window()
        if not window then return end
        return hy3
            and disp(hy3.toggle_focus_layer())
            or disp(dsp.window.cycle_next {
                    floating = not window.floating,
                    tiled = window.floating,
            })
end, { description = "Switch focus between tiled and floating windows" } }

kq -- MISC
""
    { "<D-M-n>", run "" "windowpin" }
    { "<D-n>", dsp.window.float { action = "toggle" } }
    { "<D-m>", dsp.window.fullscreen { action = "toggle" } }
    { "<D-semicolon>", run "" (path .. "kbswitch") }
    { "<D-S-Escape>", dsp.exit() }

kq -- ZOOM
""
    { "<D-z>", zoom() }
    { "<D-KP_ADD>", zoom(0.5) }
    { "<D-minus>", zoom(-0.5) }
