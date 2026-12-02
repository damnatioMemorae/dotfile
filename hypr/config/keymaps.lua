local T      = require "utils.luq".applicator.thunk
local zoom   = require "functions.zoom"
local shader = require "functions.shader"

local dsp  = hl.dsp
local disp = hl.dispatch
local hy3  = hl.plugin.hy3
--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

kmq -- APPS
{ "<D-t>", "swaync-client -t" }
    { "<D-b>", "librewolf" }
    { "<D-Return>", "ghostty" }

kmq -- PLAYER
{ "Prior", "playerctl position 10-", { locked = true, repeating = true } }
    { "Next", "playerctl position 10+", { locked = true, repeating = true } }
    { "Home", "playerctl play-pause", { locked = true } }
    { "End", "playerctl play-pause", { locked = true } }
    { "<S-Prior>", "playerctl previous", { locked = true } }
    { "<S-Next>", "playerctl next", { locked = true } }

local lua = script "lua" "$HOME/.local/share/bin/lua/" "lua"
kmq -- LUA
{ "F1", T (shader.toggle) "dark.frag", { locked = true } }
    { "F2", [[amixer sset Master 5%- && notify-send Volume "$(amixer sget Master | grep -oP '\[\K[0-9]+(?=%)' | head -1)" -t 1000]], { locked = true, repeating = true } }
    { "F3", [[amixer sset Master 5%+ && notify-send Volume "$(amixer sget Master | grep -oP '\[\K[0-9]+(?=%)' | head -1)" -t 1000]], { locked = true, repeating = true } }
    { "F4", "amixer sset Capture toggle", { locked = true } }
    { "F5", "brightnessctl set 5- && notify-send Brightness $(brightnessctl get) -t 1000", { locked = true, repeating = true } }
    { "F6", "brightnessctl set 5+ && notify-send Brightness $(brightnessctl get) -t 1000", { locked = true, repeating = true } }
    { "F7", lua "screenshot" "s flameshot", { locked = true } }
    { "<M-F7>", lua "screenshot" "a", { locked = true } }
    { "F8", run "$HOME/.local/share/bin/screenshot" "tx", { locked = true } }
    { "F11", lua "recorder" "s", { locked = true } }
    { "<M-F11>", lua "recorder" "sa", { locked = true } }
    { "Print", lua "screenshot" "m" }
    { "<D-semicolon>", lua "kbswitch" () }
    { "<D-S-bracketright>", lua "waybar" "set right" }
    { "<D-S-bracketleft>", lua "waybar" "set bottom" }
    { "<D-p>", lua "hyprpicker" () }

local rofi = "pkill -x rofi || "
kmq -- ROFI
{ "<D-o>", rofi.."gpu m" }
    { "<D-i>", rofi.."cpu m" }
    { "<D-s>", rofi.."shaders list" }
    { "<D-y>", rofi.."cliphist c" }
    { "<D-a>", rofi.."rofilaunch" }
    { "<D-w>", rofi.."awwwallselect" }
    { "<D-S-w>", rofi.."wifimenu -o i" }
    { "<D-S-t>", rofi.."themeselect" }

kmq -- SPECIAL WORKSPACE
{ "<D-Space>", dsp.workspace.toggle_special "magic" }
    { "<D-0>", dsp.window.move { workspace = "special:magic" } }
    { "<D-9>", dsp.window.move { workspace = "+0" } }
    { "<D-x>", function()
            if hl.get_workspace "special:minimized" then
                    disp (dsp.window.move { workspace = hl.get_active_workspace (), window = "tag:minimized" })
                    disp (dsp.window.clear_tags { window = "tag:minimized" })
            else
                    disp (dsp.window.tag { tag = "minimized", window = hl.get_active_window () })
                    disp (dsp.window.move { workspace = "special:minimized", follow = false })
            end
    end }

kmq -- RESIZE
{ "<D-M-left>", vresize (-20), { locked = true, repeating = true } }
    { "<D-M-right>", vresize (20), { locked = true, repeating = true } }
    { "<D-M-down>", hresize (-20), { locked = true, repeating = true } }
    { "<D-M-up>", hresize (20), { locked = true, repeating = true } }

local ws = focus "workspace"
kmq -- FOCUS WORKSPACE
{ "<D-h>", ws "-1", { locked = true, repeating = true } }
    { "<D-l>", ws "+1", { locked = true, repeating = true } }

local win = focus "direction"
kmq -- FOCUS WINDOW
{ "<D-S-h>", win "left" }
    { "<D-S-j>", win "down" }
    { "<D-S-k>", win "up" }
    { "<D-S-l>", win "right" }

local function hy3Move(dir)
        return function()
                return hy3
                    and disp (hy3.move_window (dir))
                    or disp (dsp.window.move { direction = dir })
        end
end
local function moveWs(dir)
        return T (disp) (dsp.window.move { workspace = dir })
end

kmq -- HY MOVE
{ "<D-C-h>", hy3Move "left", { locked = true, repeating = true } }
    { "<D-C-k>", hy3Move "up", { locked = true, repeating = true } }
    { "<D-C-j>", hy3Move "down", { locked = true, repeating = true } }
    { "<D-C-l>", hy3Move "right", { locked = true, repeating = true } }
    { "<D-M-h>", moveWs "-1", { locked = true, repeating = true } }
    { "<D-M-l>", moveWs "+1", { locked = true, repeating = true } }

do -- CYCLE
        local function cycleTab(which)
                local direction = case (which) {
                        left  = { "left", "prev" },
                        right = { "right", "next" } }
                return hy3
                    and disp (hy3.focus_tab { direction = direction[1], wrap = true })
                    or disp (dsp.group[direction[2]] ())
        end
        kmq
        { "<D-left>", T (cycleTab) "left", { locked = true, repeating = true } }
            { "<D-right>", T (cycleTab) "right", { locked = true, repeating = true } }
end

kmq -- HY3 GROUPS
{ "<D-e>", hy3 and T (disp) (hy3.equalize { scope = "workspace" }) }
    { "<D-j>", hy3 and T (disp) (hy3.make_group "v") }
    { "<D-k>", hy3 and T (disp) (hy3.make_group "h") }
    { "<D-g>", hy3 and T (disp) (hy3.change_group "toggletab") }
    { "<D-q>", hy3 and T (disp) (hy3.expand "expand") }
    { "<D-S-q>", hy3 and T (disp) (hy3.expand "shrink") }

kmq -- HY3 CLOSE
{ "<D-Escape>", T (disp) (dsp.window.close ()) }

kmq -- HY3 TOGGLE LAYER
{ "<D-comma>", function()
        local window = hl.get_active_window ()
        if not window then return end
        return hy3
            and disp (hy3.toggle_focus_layer ())
            or disp (dsp.window.cycle_next { floating = not window.floating, tiled = window.floating })
end, { description = "Switch focus between tiled and floating windows" } }

kmq -- MISC
{ "<D-M-n>", "windowpin" }
    { "<D-n>", dsp.window.float { action = "toggle" } }
    { "<D-m>", dsp.window.fullscreen { action = "toggle" } }
    { "<D-S-Escape>", dsp.exit () }
    { "<D-semicolon>", "kbswitch" }

kmq -- ZOOM
{ "<D-z>", zoom () }
    { "<D-KP_ADD>", zoom (0.5) }
    { "<D-minus>", zoom (-0.5) }
