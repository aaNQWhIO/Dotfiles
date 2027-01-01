#!/usr/bin/env python3
"""Плеер на рабочем столе: обложка на всю карточку, название, кнопки и прогресс.
ЛКМ по 󰋩 - следующая обложка, ПКМ - выбрать файл. Выбор запоминается для трека."""
import json, signal, subprocess
from pathlib import Path
from ui import Gtk, Gdk, GtkLayerShell, window
from gi.repository import GLib, Gio, GdkPixbuf

COVERS = Path.home() / "Pictures/Covers"
STATE = Path.home() / ".local/state/player_covers.json"
MUSIC = Path.home() / "Music"
W, H = 280, 280
IMAGES = (".png", ".jpg", ".jpeg", ".webp")

def load():
    try:
        return json.loads(STATE.read_text())
    except (OSError, ValueError):
        return {}

chosen = load()
track = {"title": "", "artist": "", "length": 0, "position": 0, "status": "Stopped"}
cache = {}

def covers():
    return sorted(str(p) for p in COVERS.glob("*") if p.suffix.lower() in IMAGES)

def cover_path():
    key = f"{track['artist']} - {track['title']}"
    if key in chosen and Path(chosen[key]).exists():
        return chosen[key]
    files = covers()
    return files[sum(key.encode()) % len(files)] if files else None

def remember(path):
    chosen[f"{track['artist']} - {track['title']}"] = path
    STATE.parent.mkdir(parents=True, exist_ok=True)
    STATE.write_text(json.dumps(chosen, ensure_ascii=False))
    area.queue_draw()

def scaled(path):  # обрезка "по заполнению", хранится только текущая обложка
    if path not in cache:
        cache.clear()
        try:
            _, w, h = GdkPixbuf.Pixbuf.get_file_info(path)
            k = max(W / w, H / h)
            cache[path] = GdkPixbuf.Pixbuf.new_from_file_at_scale(path, round(w * k), round(h * k), False)
        except (GLib.Error, TypeError, ZeroDivisionError):
            cache[path] = None
    return cache[path]

def draw(_, cr):
    cr.set_source_rgb(0.16, 0.15, 0.15)
    cr.paint()
    path = cover_path()
    picture = scaled(path) if path else None
    if picture:
        Gdk.cairo_set_source_pixbuf(cr, picture, (W - picture.get_width()) / 2, (H - picture.get_height()) / 2)
        cr.paint()
    cr.set_source_rgba(0.0, 0.0, 0.0, 0.78)  # подложка под текст
    cr.rectangle(0, H - 58, W, 58)
    cr.fill()
    share = min(1, track["position"] / track["length"]) if track["length"] else 0
    cr.set_source_rgb(0.96, 0.89, 0.86)
    cr.rectangle(0, H - 3, W * share, 3)
    cr.fill()
    cr.set_source_rgb(0.96, 0.89, 0.86)
    cr.select_font_face("JetBrainsMono Nerd Font")
    for text, size, y in ((track["title"] or "Ничего не играет", 14, H - 34), (track["artist"], 11, H - 14)):
        cr.set_font_size(size)
        if cr.text_extents(text).x_advance > W - 24:
            while text and cr.text_extents(text + "…").x_advance > W - 24:
                text = text[:-1]
            text += "…"
        cr.move_to(12, y)
        cr.show_text(text)

def playerctl(*args):
    return subprocess.run(["playerctl", *args], capture_output=True, text=True)

def control(_, action):
    if action == "play-pause" and playerctl("status").returncode != 0:
        subprocess.Popen(["mpv", "--no-video", "--shuffle", str(MUSIC)], start_new_session=True)
    else:
        subprocess.Popen(["playerctl", action])

def update_position():  # работает и на паузе, поэтому полоса не обнуляется
    try:
        track["position"] = float(playerctl("position").stdout)
    except ValueError:
        track["position"] = 0
    area.queue_draw()

def tick():
    if track["status"] == "Playing":
        update_position()
    return True

def choose_file():
    dialog = Gtk.FileChooserDialog(title="Обложка для трека", action=Gtk.FileChooserAction.OPEN)
    dialog.add_buttons("Отмена", Gtk.ResponseType.CANCEL, "Выбрать", Gtk.ResponseType.OK)
    images = Gtk.FileFilter()
    images.add_pixbuf_formats()
    dialog.add_filter(images)
    dialog.set_current_folder(str(COVERS))
    if dialog.run() == Gtk.ResponseType.OK:
        remember(dialog.get_filename())
    dialog.destroy()

def cover_click(_, event):
    if event.button == 3:
        choose_file()
    elif covers():
        files, current = covers(), cover_path()
        remember(files[(files.index(current) + 1) % len(files) if current in files else 0])
    return True

def on_track(stream, result):
    line, _ = stream.read_line_finish_utf8(result)
    if line is None:
        return
    status, artist, title, length = (line.split("\t") + ["", "", "", ""])[:4]
    track.update(status=status, artist=artist, title=title,
                 length=int(length) / 1e6 if length.isdigit() else 0)
    play.set_label("󰏤" if status == "Playing" else "󰐊")
    update_position()
    stream.read_line_async(GLib.PRIORITY_DEFAULT, None, on_track)

win = window("player-widget", GtkLayerShell.Layer.BOTTOM, (GtkLayerShell.Edge.BOTTOM, GtkLayerShell.Edge.RIGHT), 24)
box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, margin=6, spacing=4)
area = Gtk.DrawingArea()
area.set_size_request(W, H)
area.connect("draw", draw)
box.add(area)
row = Gtk.Box(homogeneous=True)
for icon, action in (("󰒮", "previous"), ("󰐊", "play-pause"), ("󰒭", "next"), ("󰋩", None)):
    button = Gtk.Button(label=icon)
    button.get_style_context().add_class("icon")
    if action:
        button.connect("clicked", control, action)
    else:
        button.connect("button-press-event", cover_click)
    if action == "play-pause":
        play = button
    row.add(button)
box.add(row)
win.add(box)
win.show_all()

# Смену трека playerctl присылает сам; раз в секунду обновляется только позиция
follow = subprocess.Popen(
    ["playerctl", "--follow", "metadata", "--format", "{{status}}\t{{artist}}\t{{title}}\t{{mpris:length}}"],
    stdout=subprocess.PIPE)
reader = Gio.DataInputStream.new(Gio.UnixInputStream.new(follow.stdout.fileno(), False))
reader.read_line_async(GLib.PRIORITY_DEFAULT, None, on_track)
GLib.timeout_add_seconds(1, tick)
GLib.unix_signal_add(GLib.PRIORITY_DEFAULT, signal.SIGTERM, Gtk.main_quit)
try:
    Gtk.main()
finally:
    follow.terminate()
