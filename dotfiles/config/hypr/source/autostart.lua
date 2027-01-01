hl.on("hyprland.start", function()
    for _, cmd in ipairs({
        "dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP HYPRLAND_INSTANCE_SIGNATURE",
        "systemctl --user start hyprpolkitagent",
        "hyprctl setcursor Bibata-Modern-Ice 24",
        "gsettings set org.gnome.desktop.interface color-scheme prefer-dark",
        "gsettings set org.gnome.desktop.interface cursor-size 24",
        "hyprpaper", "hypridle", "waybar", "swaync", "udiskie",
        "wl-paste --type text --watch cliphist store",
        "wl-paste --type image --watch cliphist store",
        "~/.config/hypr/scripts/player.py",
        "sleep 1 && ~/.config/hypr/scripts/live.sh",  -- после hyprpaper, чтобы оказаться поверх
    }) do
        hl.exec_cmd(cmd)
    end
end)
