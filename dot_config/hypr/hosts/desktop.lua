-- Desktop: two external monitors, EurKEY layout, mouse.
-- Also the fallback for any hostname without its own file here.

require("modules/monitors")
require("modules/workspaces")

hl.config({
    input = {
        kb_layout = "eu",
        sensitivity = -0.7, -- -1.0 - 1.0, 0 means no modification.
    },
})

hl.on("hyprland.start", function()
    hl.exec_cmd(
        [[wpctl set-mute "Starship/Matisse HD Audio Controller Analog Stereo" 0 && wpctl set-volume "Starship/Matisse HD Audio Controller Analog Stereo" 1]])
    hl.exec_cmd("nm-applet")
    hl.exec_cmd("spotify", { workspace = "7" })
    -- Wrapper self-heals Vencord-asr damage
    hl.exec_cmd("/home/alexiz/.local/bin/discord", { workspace = "6" })
end)

-- App-to-workspace pins
hl.window_rule({
    name = "steam",
    match = {
        class = "^(steam)$"
    },
    workspace = "5"
})

hl.window_rule({
    name = "discord",
    match = {
        class = "^(discord)$"
    },
    workspace = "6"
})

-- Read by the shared modules.
host = {
    screenshot_output = "DP-1",
}
