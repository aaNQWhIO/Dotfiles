-- Бинды срабатывают по первой раскладке (us) и при русской, дубли Cyrillic_* не нужны.
local m = "SUPER"
local d = hl.dsp
local s = "~/.config/hypr/scripts/"
local function run(keys, cmd, opts) hl.bind(keys, d.exec_cmd(cmd), opts) end

run(m .. " + Q", "alacritty")
run(m .. " + F", "nautilus")
run(m .. " + B", "firefox")
run(m .. " + R", "pkill rofi || rofi -show drun")
run(m .. " + E", "pkill rofi || " .. s .. "powermenu.sh")
run(m .. " + X", "pkill rofi || " .. s .. "clipboard.sh")
run(m .. " + A", "pkill rofi || " .. s .. "audio.sh")
run(m .. " + N", "swaync-client -t -sw")
run(m .. " + W", s .. "live.sh toggle")
run(m .. " + D", "pkill -f '^python3 .*panel\\.py' || " .. s .. "panel.py")
run(m .. " + Z", "pkill -f '^python3 .*player\\.py' || " .. s .. "player.py")

hl.bind(m .. " + C", d.window.close())
hl.bind(m .. " + M", d.exit())
hl.bind(m .. " + V", d.window.float({ action = "toggle" }))
hl.bind(m .. " + T", d.window.float({ action = "toggle" }))
hl.bind(m .. " + P", d.window.pseudo())
hl.bind(m .. " + O", d.window.fullscreen({ mode = "fullscreen", action = "toggle" }))
hl.bind(m .. " + SHIFT + F", d.window.fullscreen({ mode = "maximized", action = "toggle" }))
hl.bind(m .. " + G", d.group.toggle())

for _, dir in ipairs({ "left", "right", "up", "down" }) do
    hl.bind(m .. " + " .. dir, d.focus({ direction = dir }))
end
for i = 1, 6 do
    hl.bind(m .. " + " .. i, d.focus({ workspace = i }))
    hl.bind(m .. " + SHIFT + " .. i, d.window.move({ workspace = i }))
end
hl.bind(m .. " + S", d.workspace.toggle_special("magic"))
hl.bind(m .. " + SHIFT + S", d.window.move({ workspace = "special:magic" }))
hl.bind(m .. " + mouse_down", d.focus({ workspace = "e+1" }))
hl.bind(m .. " + mouse_up", d.focus({ workspace = "e-1" }))
hl.bind(m .. " + mouse:272", d.window.drag(), { mouse = true })
hl.bind(m .. " + mouse:273", d.window.resize(), { mouse = true })

run("Print", s .. "screenshot.sh full")
run("CTRL + Print", s .. "screenshot.sh full")
run("SHIFT + Print", s .. "screenshot.sh area")

local rep = { locked = true, repeating = true }
run("XF86AudioRaiseVolume", "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+", rep)
run("XF86AudioLowerVolume", "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-", rep)
run("XF86AudioMute", "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle", { locked = true })
run("XF86AudioMicMute", "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle", { locked = true })
run("XF86AudioNext", "playerctl next", { locked = true })
run("XF86AudioPrev", "playerctl previous", { locked = true })
run("XF86AudioPlay", "playerctl play-pause", { locked = true })
run("XF86AudioPause", "playerctl play-pause", { locked = true })
