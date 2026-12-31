#!/usr/bin/env python3
"""Быстрая панель (сеть, не беспокоить, обои, звук, питание). Живёт, только пока открыта."""
import os, subprocess
from pathlib import Path
from ui import Gtk, Gdk, GtkLayerShell, window

HERE = Path(__file__).resolve().parent

def out(*cmd):
    try:
        return subprocess.run(cmd, capture_output=True, text=True, timeout=2).stdout.strip()
    except (OSError, subprocess.TimeoutExpired):
        return ""

def run(cmd, close=True):
    subprocess.Popen(cmd, shell=True, start_new_session=True)
    if close:
        Gtk.main_quit()

def label(text, cls=None, **kw):
    item = Gtk.Label(label=text, xalign=0, **kw)
    if cls:
        item.get_style_context().add_class(cls)
    return item

def tile(icon, name, value, action):
    button = Gtk.Button()
    button.get_style_context().add_class("tile")
    row = Gtk.Box(spacing=10)
    text = Gtk.Box(orientation=Gtk.Orientation.VERTICAL)
    state = label(value, "dim", max_width_chars=13, ellipsize=3)
    text.add(label(name))
    text.add(state)
    row.add(label(icon, "icon"))
    row.add(text)
    button.add(row)
    button.connect("clicked", action, state)
    return button

def network():
    for line in out("nmcli", "-t", "-f", "NAME,TYPE", "connection", "show", "--active").splitlines():
        name, kind = line.rsplit(":", 1)
        if kind != "loopback":
            return name
    return "нет подключения"

def dnd(button, state):
    state.set_text("Вкл" if out("swaync-client", "-d", "-sw") == "true" else "Выкл")

def live(button, state):
    on = subprocess.run(["pgrep", "-x", "sevlive"], capture_output=True).returncode == 0
    run(f"'{HERE}/live.sh' toggle", close=False)
    state.set_text("Выкл" if on else "Вкл")

win = window("quick-panel", GtkLayerShell.Layer.OVERLAY, (GtkLayerShell.Edge.TOP, GtkLayerShell.Edge.RIGHT), 6)
GtkLayerShell.set_keyboard_mode(win, GtkLayerShell.KeyboardMode.ON_DEMAND)
box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=8, margin=10)
box.set_size_request(320, -1)

grid = Gtk.Grid(row_spacing=6, column_spacing=6, column_homogeneous=True)
current = Path.home() / ".local/state/wallpaper"
wall = current.read_text().strip() if current.exists() else "bg_a_landscape_with_mountains_and_trees.jpg"
tiles = [
    ("󰈀", "Сеть", network(), lambda *_: run("alacritty --class nmtui -e nmtui")),
    ("󰂛", "Не беспокоить", "Вкл" if out("swaync-client", "-D") == "true" else "Выкл", dnd),
    ("󰋩", "Обои", Path(wall).stem, lambda *_: run(f"'{HERE}/wallpaper.sh'")),
    ("󰚀", "Живые обои", "Вкл" if out("pgrep", "-x", "sevlive") else "Выкл", live),
]
for i, spec in enumerate(tiles):
    grid.attach(tile(*spec), i % 2, i // 2, 1, 1)
box.add(grid)

row = Gtk.Box(spacing=6)
volume = Gtk.Scale.new_with_range(Gtk.Orientation.HORIZONTAL, 0, 100, 5)
volume.set_draw_value(False)
level = out("wpctl", "get-volume", "@DEFAULT_AUDIO_SINK@").split()
value = round(float(level[1]) * 100) if len(level) > 1 else 0
volume.set_value(value)
percent = label(f"{value}%", width_chars=4)

def set_volume(scale):
    v = int(scale.get_value())
    percent.set_text(f"{v}%")
    subprocess.Popen(["wpctl", "set-volume", "@DEFAULT_AUDIO_SINK@", f"{v}%"])

volume.connect("value-changed", set_volume)
outputs = Gtk.Button(label="›")
outputs.connect("clicked", lambda *_: run(f"'{HERE}/audio.sh'"))
row.pack_start(label("󰕾", "icon"), False, False, 4)
row.pack_start(volume, True, True, 0)
row.pack_start(percent, False, False, 0)
row.pack_start(outputs, False, False, 0)
box.add(row)

power = Gtk.Box(halign=Gtk.Align.END, spacing=2)
for icon, tip, cmd in (
    ("󰌾", "Блокировка", "loginctl lock-session"),
    ("󰤄", "Сон", "systemctl suspend"),
    ("󰍃", "Выход", f"'{HERE}/powermenu.sh' Logout"),
    ("󰜉", "Перезагрузка", f"'{HERE}/powermenu.sh' Reboot"),
    ("󰐥", "Выключение", f"'{HERE}/powermenu.sh' Shutdown"),
):
    button = Gtk.Button(label=icon, tooltip_text=tip)
    button.get_style_context().add_class("icon")
    button.connect("clicked", lambda _, c=cmd: run(c))
    power.add(button)
box.add(power)

win.add(box)
win.connect("key-press-event", lambda _, e: e.keyval == Gdk.KEY_Escape and Gtk.main_quit())
win.show_all()
Gtk.main()
