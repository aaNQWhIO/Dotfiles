#!/usr/bin/env bash
# Выбор обоев из /home/Images/Wallpaper
dir=/home/Images/Wallpaper
file=$(cd "$dir" && ls | grep -iE '\.(png|jpe?g)$' | rofi -dmenu -i -p 'Обои') || exit 0
hyprctl hyprpaper wallpaper ",$dir/$file,cover"
sed -i "s|^\( *path = \).*|\1$dir/$file|" ~/.config/hypr/hyprpaper.conf
mkdir -p ~/.local/state && echo "$file" > ~/.local/state/wallpaper
