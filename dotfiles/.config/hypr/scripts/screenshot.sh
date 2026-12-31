#!/usr/bin/env bash
dir=/home/Images/Screenshot; mkdir -p "$dir"
f="$dir/$(date +%F_%H-%M-%S).png"
if [[ $1 == area ]]; then
  area=$(slurp) || exit 0
  grim -g "$area" "$f"
else
  grim "$f"
fi
wl-copy < "$f" && notify-send 'Снимок сохранён' "$f"
