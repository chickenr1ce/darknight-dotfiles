-- • ▌ ▄ ·. ▪  .▄▄ ·  ▄▄· 
-- ·██ ▐███▪██ ▐█ ▀. ▐█ ▌▪
-- ▐█ ▌▐▌▐█·▐█·▄▀▀▀█▄██ ▄▄
-- ██ ██▌▐█▌▐█▌▐█▄▪▐█▐███▌
-- ▀▀  █▪▀▀▀▀▀▀ ▀▀▀▀ ·▀▀▀ 
--
hl.config({
    misc = {
        force_default_wallpaper = -1, -- Set to 0 or 1 to disable the anime mascot wallpapers
        disable_hyprland_logo = false, -- If true disables the random hyprland logo / anime girl background. :(
        render_unfocused_fps = 120, -- FPS for render_unfocused windows (Genshin, Elden Ring) on hidden workspaces
        allow_session_lock_restore = true -- Lets hyprlock take over if the Quickshell lock crashes
    },
    render = {
        cm_auto_hdr = 0 -- Don't switch monitors to HDR when an app goes fullscreen
    }
})
