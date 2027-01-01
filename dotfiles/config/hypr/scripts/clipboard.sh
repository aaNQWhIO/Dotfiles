#!/usr/bin/env bash
sel=$(cliphist list | rofi -sync -dmenu -i -p Буфер -display-columns 2) || exit 0
printf '%s' "$sel" | cliphist decode | wl-copy
