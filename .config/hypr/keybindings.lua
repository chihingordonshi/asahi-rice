
---------------------
---- KEYBINDINGS ----
---------------------

local mainMod = "SUPER" -- Sets "Windows" key as main modifier

-- Toggle English/Rime globally; IBus shares the selected engine across windows.
hl.bind(mainMod .. " + R", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.local/bin/ibus-language toggle"))

hl.bind(mainMod .. " + Q", hl.dsp.exec_cmd(terminal .. " --class terminal"))
-- logind must ignore this key; see setup/logind-power-button.conf.
hl.bind("XF86PowerOff", hl.dsp.exec_cmd(terminal .. " --class terminal"), { ignore_mods = true })
hl.bind(mainMod .. " + SHIFT + C", hl.dsp.window.close())
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + F", hl.dsp.window.float({ action = "toggle" }))

hl.bind(mainMod .. " + X", ToggleNoctaliaVisibility)
hl.bind("ALT_R + SLASH", ToggleNoctaliaVisibility)
hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())
hl.bind(mainMod .. " + U", hl.dsp.layout("togglesplit")) -- Dwindle only
hl.bind(mainMod .. " + SHIFT + L", resize_monitor_2x)

-- Move focus with mainMod + arrow keys
hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + J",     hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + K",     hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))

-- Move between numbered workspaces without wrapping left of workspace 1
local function step_workspace(offset)
    local active = hl.get_active_workspace()
    if active and active.id + offset >= 1 then
        GoToWorkspace(active.id + offset)
    end
end

hl.bind(mainMod .. " + H", function() step_workspace(-1) end)
hl.bind(mainMod .. " + L", function() step_workspace(1) end)

-- Switch workspaces with mainMod + [0-9]
-- Move active window to a workspace with mainMod + SHIFT + [0-9]
for i = 1, 10 do
    local key = i % 10 -- 10 maps to key 0
    hl.bind(mainMod .. " + " .. key,             function() GoToWorkspace(i) end)
    hl.bind(mainMod .. " + SHIFT + " .. key,     function() MoveWindowToWorkspace(i) end)
end

-- Special workspaces (scratchpads)
hl.bind(mainMod .. " + S",         hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))
hl.bind(mainMod .. " + SPACE",         hl.dsp.workspace.toggle_special("calendar"))
hl.bind(mainMod .. " + SHIFT + SPACE", hl.dsp.window.move({ workspace = "special:calendar" }))

-- Jump to / move current window to the first empty workspace
hl.bind(mainMod .. " + G",         GoToFirstEmptyWorkspace)
hl.bind(mainMod .. " + SHIFT + G", MoveWindowToFirstEmptyWorkspace)

-- Scroll through existing workspaces with mainMod + scroll
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Resize windows with mainMod + Shift + Arrowkey
hl.bind(mainMod .. " + SHIFT + left", hl.dsp.window.resize({ x = -25, y = 0, relative = true }), { repeating = true })
hl.bind(mainMod .. " + SHIFT + right", hl.dsp.window.resize({ x = 25, y = 0, relative = true }), { repeating = true })
hl.bind(mainMod .. " + SHIFT + up", hl.dsp.window.resize({ x = 0, y = -15, relative = true }), { repeating = true })
hl.bind(mainMod .. " + SHIFT + down", hl.dsp.window.resize({ x = 0, y = 15, relative = true }), { repeating = true })

-- Laptop multimedia keys for volume and LCD brightness
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.local/bin/waybar-level volume up"),     { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.local/bin/waybar-level volume down"),   { locked = true, repeating = true })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd(os.getenv("HOME") .. "/.local/bin/waybar-level volume toggle"), { locked = true, repeating = true })
hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),   { locked = true, repeating = true })
hl.bind("XF86MonBrightnessUp",  hl.dsp.exec_cmd(os.getenv("HOME") .. "/.local/bin/waybar-level brightness up"),   { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown",hl.dsp.exec_cmd(os.getenv("HOME") .. "/.local/bin/waybar-level brightness down"), { locked = true, repeating = true })

-- Touch Bar keyboard backlight keys (separate from LCD brightness)
hl.bind("XF86KbdBrightnessUp",   hl.dsp.exec_cmd("brightnessctl -c leds -d kbd_backlight set +10%"), { repeating = true })
hl.bind("XF86KbdBrightnessDown", hl.dsp.exec_cmd("brightnessctl -c leds -d kbd_backlight set 10%-"), { repeating = true })

-- Requires playerctl
hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),   { locked = true })

-- Native Noctalia capture: save and copy, with all outputs for full-screen shots.
hl.bind(mainMod .. " + A",         hl.dsp.exec_cmd("noctalia msg screenshot-region"))
hl.bind(mainMod .. " + SHIFT + A", hl.dsp.exec_cmd("noctalia msg screenshot-fullscreen all"))

-- Create spacer window with mainMod + N
hl.bind(mainMod .. " + N", hl.dsp.exec_cmd("kitty --class spacer &"))

-- Open browser with mainMod + W
hl.bind(mainMod .. " + W", hl.dsp.exec_cmd(browser))

-- App launcher
hl.bind(mainMod .. " + D", hl.dsp.exec_cmd("noctalia msg panel-toggle launcher"))

-- Sticky
hl.bind(mainMod .. " + V", hl.dsp.exec_cmd("kitty --class sticky -e vim \"$HOME/sticky/$(date '+%Y-%m-%d-%H:%M:%S').txt\""))
