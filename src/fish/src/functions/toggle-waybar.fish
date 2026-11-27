# Fish autoloads this file as a function definition only.
# Do not call the function at the bottom — `fish -c 'toggle-waybar'` would
# run it twice and then SIGHUP the bar when the shell exits (visible flash).

function toggle-waybar --argument-names bar
    if test -z "$bar"
        set bar top
    end

    set -l config
    set -l pid_file
    switch $bar
        case top
            set config "$HOME/.config/waybar/config.jsonc"
            set pid_file /tmp/waybar-hyprlain-top.pid
        case bottom
            set config "$HOME/.config/waybar/config-bottom.jsonc"
            set pid_file /tmp/waybar-hyprlain-bottom.pid
        case '*'
            echo "Usage: toggle-waybar top|bottom" >&2
            return 1
    end

    set -l style "$HOME/.config/waybar/style.css"

    set -l pids
    for pid in (pgrep -x waybar)
        set -l cmd (ps -p $pid -o args=)
        if string match -q -- "*$config*" $cmd
            set -a pids $pid
        end
    end

    if test -e $pid_file
        set -l stored (cat $pid_file)
        if test -n "$stored" -a -d /proc/$stored
            set -a pids $stored
        end
        rm -f $pid_file
    end

    if test (count $pids) -gt 0
        set pids (printf '%s\n' $pids | sort -u)
        kill $pids 2>/dev/null
        echo "Waybar ($bar) stopped."
        return 0
    end

    waybar -s $style -c $config >/dev/null 2>&1 &
    disown
    echo $last_pid >$pid_file
    echo "Waybar ($bar) started with PID $last_pid."
end
