#!/usr/bin/env bash
# Point hyprlain-managed ~/.config paths at this repo so it is the source of
# truth. Does not replace ~/.config itself (other apps still live in ~/dots).

set -euo pipefail

THISDIR=$(dirname "$(realpath "$0")")
REPO=$(dirname "$THISDIR")
CFG="${HOME}/.config"

link() {
	local dest="$1"
	local src="$2"

	if [[ ! -e "$src" ]]; then
		echo "skip (missing): $src"
		return 0
	fi

	if ! mkdir -p "$(dirname "$dest")" 2>/dev/null; then
		echo "skip (permission): $dest"
		return 0
	fi

	if [[ -L "$dest" ]]; then
		local cur want
		cur=$(readlink -f "$dest" || true)
		want=$(readlink -f "$src")
		if [[ "$cur" == "$want" ]]; then
			echo "ok  $dest"
			return 0
		fi
		rm "$dest" 2>/dev/null || { echo "skip (permission): $dest"; return 0; }
	elif [[ -e "$dest" ]]; then
		local bak="${dest}.hyprlainlive"
		local n=1
		while [[ -e "$bak" ]]; do
			bak="${dest}.hyprlainlive.${n}"
			n=$((n + 1))
		done
		if ! mv "$dest" "$bak" 2>/dev/null; then
			if ! rm -f "$dest" 2>/dev/null; then
				echo "skip (permission): $dest"
				return 0
			fi
			echo "warn no backup: $dest"
		fi
	fi

	if ! ln -sfn "$src" "$dest" 2>/dev/null; then
		echo "skip (permission): $dest"
		return 0
	fi
	echo "link $dest -> $src"
}

# Whole directories (repo layout matches XDG)
link "${CFG}/hypr"          "${REPO}/src/hyprland/src/hypr"
link "${CFG}/assets"        "${REPO}/src/hyprland/src/assets"
link "${CFG}/niri"          "${REPO}/src/niri/src/niri"
link "${CFG}/fish/functions" "${REPO}/src/fish/src/functions"

# Files inside dirs that also hold unrelated dots leftovers
link "${CFG}/waybar/config.jsonc"   "${REPO}/src/hyprland/src/waybar/config.jsonc"
link "${CFG}/waybar/config-bottom.jsonc" "${REPO}/src/hyprland/src/waybar/config-bottom.jsonc"
link "${CFG}/waybar/style.css"      "${REPO}/src/hyprland/src/waybar/style.css"
link "${CFG}/waybar/palette.css"    "${REPO}/src/hyprland/src/waybar/palette.css"
link "${CFG}/waybar/power_menu.xml" "${REPO}/src/hyprland/src/waybar/power_menu.xml"
link "${CFG}/waybar/scripts"        "${REPO}/src/hyprland/src/waybar/scripts"
link "${CFG}/wlogout/style.css"     "${REPO}/src/hyprland/src/wlogout/style.css"
link "${CFG}/dunst/dunstrc"         "${REPO}/src/hyprland/src/dunst/dunstrc"
link "${CFG}/neofetch/config.conf"  "${REPO}/src/hyprland/src/neofetch/config.conf"
link "${CFG}/neofetch/logo"         "${REPO}/src/hyprland/src/neofetch/logo"
link "${CFG}/kitty/kitty.conf"      "${REPO}/src/hyprland/src/kitty/kitty.conf"
link "${CFG}/kitty/current-theme.conf" "${REPO}/src/hyprland/src/kitty/current-theme.conf"
link "${CFG}/kitty/themes/hyprlain.conf" "${REPO}/src/hyprland/src/kitty/themes/hyprlain.conf"
link "${CFG}/kitty/themes/hyprlain.conf-colors" "${REPO}/src/hyprland/src/kitty/themes/hyprlain-colors.conf"
link "${CFG}/fish/config.fish"      "${REPO}/src/fish/src/config.fish"
link "${CFG}/starship.toml"         "${REPO}/src/fish/src/starship.toml"
link "${CFG}/rofi/themes/Hyprlain.rasi" "${REPO}/src/rofi/src/Hyprlain.rasi"
link "${CFG}/rofi/config.rasi"      "${REPO}/src/rofi/src/config.rasi"
link "${CFG}/rofi/launchers"        "${REPO}/src/rofi/src/launchers"
link "${CFG}/rofi/wallpaper"        "${REPO}/src/rofi/src/wallpaper"
link "${CFG}/noctalia/config.toml"  "${REPO}/src/noctalia/src/config.toml"
link "${CFG}/noctalia/bar.toml"     "${REPO}/src/noctalia/src/bar.toml"
link "${CFG}/noctalia/shell.toml"   "${REPO}/src/noctalia/src/shell.toml"
link "${CFG}/noctalia/palettes/Hyprlain.json" "${REPO}/src/noctalia/src/palettes/Hyprlain.json"

chmod +x "${CFG}/rofi/launchers/"*.sh "${CFG}/rofi/wallpaper/wallpaper.sh" 2>/dev/null || true

echo
echo "Rice configs now follow ${REPO}."
echo "~/.config itself is unchanged (still your other app configs)."
echo "Reload Hyprland / niri for compositor changes to apply."
