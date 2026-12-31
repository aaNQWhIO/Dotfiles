for i = 1, 6 do
    hl.workspace_rule({ workspace = tostring(i), persistent = true })
end

hl.window_rule({ name = "no-maximize", match = { class = ".*" }, suppress_event = "maximize" })
hl.window_rule({
    name = "xwayland-drag-fix",
    match = { class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false },
    no_focus = true,
})
hl.window_rule({
    name = "dialogs",
    match = { class = "^(org.pulseaudio.pavucontrol|nm-connection-editor|nmtui|org.gnome.FileRoller)$" },
    float = true, center = true, size = { 800, 600 },
})
hl.window_rule({ name = "no-sleep-fullscreen", match = { class = ".*" }, idle_inhibit = "fullscreen" })
hl.layer_rule({ name = "rofi-anim", match = { namespace = "^rofi$" }, animation = "fade" })
