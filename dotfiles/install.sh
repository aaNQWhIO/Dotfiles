#!/usr/bin/env bash
# Запускать от обычного пользователя из папки dotfiles. Старые конфиги сохраняются в бэкап.
set -euo pipefail
cd "$(dirname "$0")"
backup=~/.config-backup-$(date +%F_%H%M%S); mkdir -p "$backup" ~/.config ~/Music
for d in .config/*/; do
  n=$(basename "$d")
  [[ -e ~/.config/$n ]] && cp -a ~/.config/"$n" "$backup/"
  mkdir -p ~/.config/"$n"; cp -a "$d." ~/.config/"$n"/
done
chmod +x ~/.config/hypr/scripts/*.{sh,py} ~/.config/waybar/scripts/* ~/.config/hypr/hyprlock/greeting.sh
mkdir -p ~/Pictures/{Wallpaper,Screenshot,Covers,Avatar}
[[ -d ~/Images ]] && cp -an ~/Images/. ~/Pictures/   # переносим из Images, оригинал остаётся
make -C extras/sevlive
sudo install -Dm755 extras/sevlive/sevlive /usr/local/bin/sevlive
echo "Готово. Бэкап: $backup"
