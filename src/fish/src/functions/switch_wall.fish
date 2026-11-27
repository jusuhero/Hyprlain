function switch_wall --argument-names input_path
    set -l root $WALLPAPER_DIR
    if test -z "$root"
        set root "$HOME/.config/assets/media"
    end

    set -l p $input_path
    if string match -q '~*' -- $p
        set p (string replace -r '^~' $HOME -- $p)
    end

    if not string match -q '/*' -- $p
        if test -f "$root/$p"
            set p "$root/$p"
        else if test -f "$p"
            set p (realpath "$p")
        end
    end

    if not test -f "$p"
        echo "Invalid wallpaper path: $input_path"
        return 1
    end

    set -l abs (realpath "$p")
    if pgrep -x noctalia >/dev/null
        noctalia msg wallpaper-set "$abs"
    end
    wallpaper_init "$abs"
    notify-send "Wallpaper switched" "$abs"
end
