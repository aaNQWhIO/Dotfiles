#!/usr/bin/env bash
# Живые обои (sevlive): персонаж из букв поверх обычных обоев. "toggle" - вкл/выкл.
off=~/.local/state/live-off; mkdir -p ~/.local/state
if [[ $1 == toggle ]]; then
  if pkill -x sevlive; then touch "$off"; exit; fi
  rm -f "$off"
fi
[[ -e $off ]] && exit
#                    фон    буквы  яркие  приглуш. 2      акцент яркий  золото
exec sevlive sev F5E3DC 3D2B27 1F1412 6B5650 8C7670 9E4A3A B5493E 8A6414
