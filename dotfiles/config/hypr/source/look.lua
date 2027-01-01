-- Тёмные приложения, рамки: #F5E3DC (активное окно) и #9C8C87 (неактивное)
hl.config({
    general = {
        gaps_in = 5, gaps_out = 5, border_size = 2,
        col = { active_border = "rgba(f5e3dcff)", inactive_border = "rgba(9c8c87ff)" },
        layout = "dwindle", allow_tearing = false,
    },
    decoration = {
        rounding = 0,
        blur = { enabled = false },   -- blur заметно грузит GPU
        shadow = { enabled = true, range = 6, render_power = 3, color = "rgba(00000066)" },
    },
    animations = { enabled = true },
    dwindle = { preserve_split = true },
    misc = {
        disable_hyprland_logo = true, disable_splash_rendering = true,
        force_default_wallpaper = 0, focus_on_activate = true,
        mouse_move_enables_dpms = true, key_press_enables_dpms = true,
        enable_swallow = true, swallow_regex = "^(Alacritty)$",
    },
    input = {
        kb_layout = "us,ru", kb_options = "grp:alt_shift_toggle",
        follow_mouse = 1, sensitivity = 0,
    },
})

-- Короткие анимации; бесконечная анимация рамки убрана (постоянно рисовала кадры)
hl.curve("quint", { type = "bezier", points = { {0.23, 1}, {0.32, 1} } })
hl.animation({ leaf = "global",     enabled = true, speed = 4,   bezier = "quint" })
hl.animation({ leaf = "windows",    enabled = true, speed = 3.5, bezier = "quint", style = "popin 90%" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 3,   bezier = "quint", style = "slide" })
hl.animation({ leaf = "layers",     enabled = true, speed = 2,   bezier = "quint", style = "fade" })
