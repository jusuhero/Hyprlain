function wallpaper_init
    set -l wall $argv[1]
    if test -z "$wall"
        set wall "$HOME/.config/assets/media/anim/bg_dark_anim_0_08.gif"
    end

    if not test -f "$wall"
        echo "Wallpaper not found: $wall" >&2
        return 1
    end

    # Hyprland rejects rgb/bgr (WAYLAND PROTOCOL ERROR: Format invalid).
    # niri needs rgb to avoid the blue/magenta channel swap from argb.
    set -l daemon_args --no-cache
    if test -n "$NIRI_SOCKET"
        set -a daemon_args -f rgb
    end

    if not __awww_ready
        __awww_spawn $daemon_args
        or return 1
    end

    awww img "$wall" >/dev/null 2>&1

    # Leftover daemon from the other compositor can die on the first img.
    if not __awww_ready
        __awww_spawn $daemon_args
        or return 1
        awww img "$wall"
        or return 1
    end
end

function __awww_ready
    pgrep -x awww-daemon >/dev/null
    and awww query >/dev/null 2>&1
end

function __awww_spawn
    pkill -x awww-daemon 2>/dev/null
    sleep 0.1
    awww-daemon $argv >/dev/null 2>&1 &
    disown
    for i in (seq 1 50)
        if __awww_ready
            return 0
        end
        sleep 0.1
    end
    echo "awww-daemon failed to start" >&2
    return 1
end
