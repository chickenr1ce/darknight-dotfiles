-- ▄▄▄▄· ▪   ▐ ▄ ·▄▄▄▄  .▄▄ · 
-- ▐█ ▀█▪██ •█▌▐███▪ ██ ▐█ ▀. 
-- ▐█▀▀█▄▐█·▐█▐▐▌▐█· ▐█▌▄▀▀▀█▄
-- ██▄▪▐█▐█▌██▐█▌██. ██ ▐█▄▪▐█
-- ·▀▀▀▀ ▀▀▀▀▀ █▪▀▀▀▀▀•  ▀▀▀▀ 
--
-- See https://wiki.hypr.land/Configuring/Basics/Binds
--
-- 
local mainMod = "SUPER" -- Sets "Windows" key as main modifier

local closeWindowBind = hl.bind(mainMod .. " + C", hl.dsp.window.close())

hl.bind(mainMod .. " + Q", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + CTRL + M",
    hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"))
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())
hl.bind(mainMod .. " + J", hl.dsp.layout("togglesplit")) -- dwindle only
hl.bind(mainMod .. " + CTRL + Q", hl.dsp.exec_cmd("~/.config/quickshell/scripts/restart.sh"))
hl.bind(mainMod .. " + S", hl.dsp.exec_cmd("spotify-launcher"))
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd(browser))
hl.bind("SUPER + SHIFT + S", hl.dsp.exec_cmd("hyprshot -m region --clipboard-only"))
hl.bind("Print", hl.dsp.exec_cmd("hyprshot -m output -m " .. host.screenshot_output))
hl.bind(mainMod .. " + V", hl.dsp.exec_cmd("cursor-clip-toggle"))
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))
hl.bind(mainMod .. " + CTRL + F", hl.dsp.window.float("toggle"))


-- quickshell binds
hl.bind(mainMod .. " + CTRL + P", hl.dsp.exec_cmd("quickshell ipc --pid $(pgrep -n -x quickshell) call power toggle"))
hl.bind(mainMod .. " + SPACE" , hl.dsp.exec_cmd("quickshell ipc --pid $(pgrep -n -x quickshell) call dashboard apps"))
hl.bind(mainMod .. " + L", hl.dsp.exec_cmd("quickshell ipc call lock lock"))



--hl.bind(mainMod .. " + SUPER_L", hl.dsp.exec_cmd("/home/alexiz/.config/rofi/launchers/type-1/launcher.sh"))
--hl.bind(mainMod .. " + SUPER_R", hl.dsp.exec_cmd("/home/alexiz/.config/rofi/launchers/type-1/launcher.sh"))

-- Move focus with mainMod + arrow keys
hl.bind(mainMod .. " + left", hl.dsp.focus({
    direction = "left"
}))
hl.bind(mainMod .. " + right", hl.dsp.focus({
    direction = "right"
}))
hl.bind(mainMod .. " + up", hl.dsp.focus({
    direction = "up"
}))
hl.bind(mainMod .. " + down", hl.dsp.focus({
    direction = "down"
}))

-- Switch workspaces with mainMod + [0-9]
-- Move active window to a workspace with mainMod + SHIFT + [0-9]
for i = 1, 10 do
    local key = i % 10 -- 10 maps to key 0
    hl.bind(mainMod .. " + " .. key, hl.dsp.focus({
        workspace = i
    }))
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({
        workspace = i
    }))
end

-- Scroll through existing workspaces with mainMod + scroll
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({
    workspace = "e+1"
}))
hl.bind(mainMod .. " + mouse_up", hl.dsp.focus({
    workspace = "e-1"
}))

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), {
    mouse = true
})
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), {
    mouse = true
})

-- Laptop multimedia keys for volume and LCD brightness
-- Brightness goes through the shell so its OSD shows; brightnessctl is the
-- fallback when no shell answers on the default config path.
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("quickshell ipc call volume up || wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), {
    locked = true,
    repeating = true
})
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("quickshell ipc call volume down || wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), {
    locked = true,
    repeating = true
})
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), {
    locked = true,
    repeating = true
})
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), {
    locked = true,
    repeating = true
})
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("quickshell ipc call brightness up || brightnessctl -e4 -n2 set 5%+"), {
    locked = true,
    repeating = true
})
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("quickshell ipc call brightness down || brightnessctl -e4 -n2 set 5%-"), {
    locked = true,
    repeating = true
})

-- Requires playerctl
local playerctl = "playerctl --ignore-player=firefox,chromium,chrome,brave,vivaldi,opera,microsoft-edge,msedge,zen,epiphany,firefox-esr,librewolf,waterfox,floorp,thorium,helium,ladybird"
hl.bind("XF86AudioNext", hl.dsp.exec_cmd(playerctl .. " next"), {
    locked = true
})
hl.bind("XF86AudioPause", hl.dsp.exec_cmd(playerctl .. " play-pause"), {
    locked = true
})
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd(playerctl .. " play-pause"), {
    locked = true
})
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd(playerctl .. " previous"), {
    locked = true
})

-- Global Keybinds
hl.bind("XF86Launch8", hl.dsp.global("discord:discord-toggle-mute"))
hl.bind("XF86Launch9", hl.dsp.global("discord:discord-toggle-deafen"))

-- Hex dictation (portal global shortcuts; key is chosen here, not in Hex Settings)
hl.bind("ALT + SPACE", hl.dsp.global("anomaly.hex:dictation"))
hl.bind("CTRL + ALT + V", hl.dsp.global("anomaly.hex:paste-last"))
hl.bind("F9", hl.dsp.global("anomaly.hex:capture"))
