#!/usr/bin/env bash
cfg=${XDG_RUNTIME_DIR:-/tmp}/waybar_cava_$$
cat > "$cfg" <<EOF
[general]
framerate = 30
bars = 24
sleep_timer = 3
[input]
method = pipewire
source = auto
[output]
method = raw
raw_target = /dev/stdout
data_format = ascii
ascii_max_range = 7
EOF
# пропускаем только строки с данными: служебные сообщения cava не попадают в панель
cava -p "$cfg" | sed -u -n '/^[0-7;]*$/{s/;//g;y/01234567/▁▂▃▄▅▆▇█/;p}'
