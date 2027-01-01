#!/usr/bin/env bash
sel=$(pactl list short sinks | cut -f2 | rofi -sync -dmenu -i -p 'Вывод звука') || exit 0
pactl set-default-sink "$sel"
