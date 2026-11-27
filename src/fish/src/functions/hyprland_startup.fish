function hyprland_startup
    set -l CNFG $HOME/.config

    # Hyprland uses waybar; noctalia (niri shell) would stack a second bar on top.
    if pgrep -x noctalia >/dev/null
        noctalia msg bar-hide 2>/dev/null
    end

    wallpaper_init

    dunst &
    hypridle &

    wl-paste --type text --watch cliphist store &
    wl-paste --type image --watch cliphist store &

    blueman-applet &
    nm-applet &

    # Restart only the default top bar; leave a toggled bottom bar alone.
    for pid in (pgrep -x waybar)
        set -l cmd (ps -p $pid -o args=)
        if string match -q -- '*config.jsonc*' $cmd; and not string match -q -- '*config-bottom.jsonc*' $cmd
            kill $pid 2>/dev/null
        end
    end
    rm -f /tmp/waybar-hyprlain-top.pid
    waybar -c $CNFG/waybar/config.jsonc -s $CNFG/waybar/style.css >/dev/null 2>&1 &
    disown
    echo $last_pid >/tmp/waybar-hyprlain-top.pid

    systemctl --user start hyprpolkitagent &
    dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP &
    systemctl --user import-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP &
end
