#!/usr/bin/env bash

WALL_DIR="$HOME/Pictures/wallpapers"
MONITOR="eDP-1"

mapfile -t WALLPAPERS < <(find "$WALL_DIR" -type f \( -iname "*.jpg" -o -iname "*.png" \) | sort)

if [ "${#WALLPAPERS[@]}" -eq 0 ]; then
  notify-send "No wallpapers found in $WALL_DIR"
  exit 1
fi

declare -A PATH_MAP
MENU=$(mktemp)
trap 'rm -f "$MENU"' EXIT

for WALL in "${WALLPAPERS[@]}"; do
  NAME=$(basename "$WALL")
  PATH_MAP["$NAME"]="$WALL"
  printf '%s\n' "$NAME" >>"$MENU"
done

SELECTED=$(wofi --dmenu --prompt "Select Wallpaper" --insensitive <"$MENU")

[ -z "$SELECTED" ] && exit 0

WALLPAPER="${PATH_MAP[$SELECTED]}"

if [ -z "$WALLPAPER" ] || [ ! -f "$WALLPAPER" ]; then
  notify-send "Wallpaper selection failed" "Could not resolve: $SELECTED"
  exit 1
fi

hyprctl hyprpaper wallpaper "$MONITOR,$WALLPAPER,cover"
ln -sf "$WALLPAPER" "$HOME/.cache/current_wallpaper"
notify-send "Wallpaper changed" "$SELECTED"
