-- Laptop: ThinkBook 15 G3, built-in panel, German keyboard, touchpad.

hl.config({
    input = {
        kb_layout = "de",
        sensitivity = 0,
        touchpad = {
            natural_scroll = true,
        },
    },
    -- XWayland apps (Steam, games) render at native pixels instead of being
    -- upscaled to 1.25 and blurred; Steam scales its own UI back up.
    xwayland = { force_zero_scaling = true },
})
hl.env("STEAM_FORCE_DESKTOPUI_SCALING", "1.25")

-- Sane defaults for whatever gets plugged in.
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })
-- Panel, external monitor order, workspaces and lid.
require("modules/docking")("eDP-1", "1.25")

-- Touchpad gestures (kept from the CachyOS default config)
hl.gesture({ fingers = 4, direction = "horizontal", action = "workspace" })

-- No nm-applet: the shell's Wi-Fi panel replaces it.

-- Read by the shared modules.
host = {
    screenshot_output = "active", -- the focused monitor; the panel is off when docked
}
