-- Hyprlain Hyprland config (Lua / Hyprland 0.55+)

require("env")
require("display")
require("styling")
require("input")
require("keybinds")
require("windowrules")
require("plugins")

hl.on("hyprland.start", function()
    -- Hyprland-owned so the daemon is not SIGHUP'd when fish -c exits.
    hl.exec_cmd("awww-daemon --no-cache")
    hl.exec_cmd("fish -c 'hyprland_startup'")
    hl.exec_cmd("hyprctl setcursor rose-pine-hyprcursor 32")
    hl.exec_cmd('gsettings set org.gnome.desktop.interface gtk-theme "hyprlain"')
    hl.exec_cmd('gsettings set org.gnome.desktop.interface color-scheme "prefer-dark"')
end)

hl.gesture({
    fingers = 3,
    direction = "horizontal",
    action = "workspace",
})
