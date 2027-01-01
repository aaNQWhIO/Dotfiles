#!/usr/bin/env bash
# Выбор обоев из ~/Pictures/Wallpaper
dir=$HOME/Pictures/Wallpaper
file=$(cd "$dir" && ls | grep -iE '\.(png|jpe?g)$' | rofi -sync -dmenu -i -p 'Обои') || exit 0
hyprctl hyprpaper wallpaper ",$dir/$file,cover"
sed -i "s|^\( *path = \).*|\1$dir/$file|" ~/.config/hypr/hyprpaper.conf
mkdir -p ~/.local/state && echo "$file" > ~/.local/state/wallpaper
