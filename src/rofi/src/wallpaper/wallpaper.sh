#!/bin/bash

ROOT="${WALLPAPER_DIR:-$HOME/.config/assets/media}"
ROOT="${ROOT/#\~/$HOME}"
ROOT=$(realpath "$ROOT") || exit 1

dir="$ROOT"

build_theme() {
    rows=$1
    cols=$2
    icon_size=$3
    echo "element{orientation:vertical;}element-text{horizontal-align:0.5;}element-icon{size:$icon_size.0000em;}listview{lines:$rows;columns:$cols;}"
}

theme="$HOME/.config/rofi/themes/Hyprlain.rasi"
ROFI_CMD=(rofi -dmenu -i -show-icons -window-title walls -theme-str "$(build_theme 3 5 6)" -theme "$theme")

is_image() {
    case "${1,,}" in
        *.gif|*.png|*.jpg|*.jpeg|*.webp|*.bmp|*.jxl|*.avif|*.heic|*.heif) return 0 ;;
        *) return 1 ;;
    esac
}

under_root() {
    case "$1" in
        "$ROOT"|"$ROOT"/*) return 0 ;;
        *) return 1 ;;
    esac
}

while true; do
    list=$(mktemp)
    if [[ "$dir" != "$ROOT" ]]; then
        printf '%s\n' '..' >>"$list"
    fi

    while IFS= read -r -d '' entry; do
        name=$(basename "$entry")
        printf '%s/\x00icon\x1ffolder\n' "$name" >>"$list"
    done < <(find "$dir" -mindepth 1 -maxdepth 1 -type d ! -name '.*' -print0 | sort -z)

    while IFS= read -r -d '' entry; do
        name=$(basename "$entry")
        is_image "$name" || continue
        printf '%s\x00icon\x1f%s\n' "$name" "$entry" >>"$list"
    done < <(find "$dir" -mindepth 1 -maxdepth 1 -type f ! -name '.*' -print0 | sort -z)

    prompt="${dir#"$ROOT"}"
    prompt="${prompt#/}"
    [[ -z "$prompt" ]] && prompt="Wallpaper"
    choice=$("${ROFI_CMD[@]}" -p "$prompt" <"$list")
    rm -f "$list"
    [[ -z "$choice" ]] && exit 0

    if [[ "$choice" == ".." ]]; then
        dir=$(dirname "$dir")
        under_root "$dir" || dir="$ROOT"
        continue
    fi

    target="$dir/${choice%/}"
    if [[ -d "$target" ]]; then
        dir=$(realpath "$target") || continue
        under_root "$dir" || dir="$ROOT"
        continue
    fi

    if [[ -f "$target" ]]; then
        fish -c "switch_wall $(printf '%q' "$target")"
        exit $?
    fi

    exit 1
done
