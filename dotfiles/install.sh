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
bars=; for ((i = 0; i < $(nproc); i++)); do bars+="{icon$i}"; done
sed -i "s/__CORES__/$bars/" ~/.config/waybar/config.jsonc
chmod +x ~/.config/hypr/scripts/*.{sh,py} ~/.config/waybar/scripts/* ~/.config/hypr/hyprlock/greeting.sh
sudo mkdir -p /home/Images/{Wallpaper,Screenshot,Covers,Avatar}
sudo chown -R "$USER": /home/Images
make -C extras/sevlive
sudo install -Dm755 extras/sevlive/sevlive /usr/local/bin/sevlive
echo "Готово. Бэкап: $backup"
