--  ▄ .▄ ▄· ▄▌ ▄▄▄·▄▄▄  
-- ██▪▐█▐█▪██▌▐█ ▄█▀▄ █·
-- ██▀▐█▐█▌▐█▪ ██▀·▐▀▀▄ 
-- ██▌▐▀ ▐█▀·.▐█▪·•▐█•█▌
-- ▀▀▀ ·  ▀ • .▀   .▀  ▀
--                  
-- Per-machine setup: hosts/<hostname>.lua, or hosts/desktop.lua if there is none.
-- Loaded first because the shared modules read the `host` table it sets.
local function read_line(path)
    local file = io.open(path, "r")
    if not file then return nil end
    local line = file:read("l")
    file:close()
    return line
end
local hostname = read_line("/etc/hostname") or "desktop"
local config_dir = (os.getenv("XDG_CONFIG_HOME") or (os.getenv("HOME") .. "/.config")) .. "/hypr"
if not read_line(config_dir .. "/hosts/" .. hostname .. ".lua") then
    hostname = "desktop"
end
require("hosts/" .. hostname)

-- Programs
require("modules/programs")

-- Autostart
require("modules/autostart")

-- Environment variables
require("modules/env")

-- Look and feel
require("modules/looks")

-- Input
require("modules/input")

-- Keybindings
require("modules/binds")

-- Window & layer rules
require("modules/windowrules")

-- Misc
require("modules/misc")
