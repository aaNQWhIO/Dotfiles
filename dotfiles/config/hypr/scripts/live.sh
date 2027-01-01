#!/usr/bin/env bash
# Живые обои (sevlive): персонаж из букв поверх обычных обоев. "toggle" - вкл/выкл.
off=~/.local/state/live-off; mkdir -p ~/.local/state
if [[ $1 == toggle ]]; then
  if pkill -x sevlive; then touch "$off"; exit; fi
  rm -f "$off"
fi
[[ -e $off ]] && exit
#                    фон    буквы  яркие  приглуш. 2      акцент яркий  золото
exec sevlive sev 000000 D9C4BC F5E3DC 9C8C87 6E605C C9A99C F5E3DC E6C7C2
