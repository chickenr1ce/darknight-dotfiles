--  ▄ .▄ ▄· ▄▌ ▄▄▄·▄▄▄  
-- ██▪▐█▐█▪██▌▐█ ▄█▀▄ █·
-- ██▀▐█▐█▌▐█▪ ██▀·▐▀▀▄ 
-- ██▌▐▀ ▐█▀·.▐█▪·•▐█•█▌
-- ▀▀▀ ·  ▀ • .▀   .▀  ▀
--                  
-- Monitors
require("modules/monitors")

-- Programs
require("modules/programs")

-- Autostart
require("modules/autostart")

-- Environment variables
require("modules/env")

-- Permissions
require("modules/workspaces")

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

-- Per-machine overrides, untracked: ~/.config/hypr/modules/host.lua
-- (laptop keyboard layout, monitors, touchpad). Absent on the desktop.
pcall(require, "modules/host")
