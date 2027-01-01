"""Общий стиль и layer-shell для панели и плеера."""
import gi
gi.require_version("Gtk", "3.0")
gi.require_version("GtkLayerShell", "0.1")
from gi.repository import Gtk, Gdk, GtkLayerShell

CSS = b"""
window { background: #32302f; border: 2px solid #F5E3DC; border-radius: 0; }
* { font-family: "JetBrainsMono Nerd Font"; font-size: 13px; color: #F5E3DC; text-shadow: none; }
button { background: none; border: none; box-shadow: none; border-radius: 5px; padding: 6px 10px; }
button:hover { background: #4a4543; }
button.tile { background: #282625; padding: 8px 12px; }
button.tile.on { background: #4a4543; }
.dim { color: #9C8C87; font-size: 12px; }
.icon { font-size: 17px; }
scale trough { min-height: 3px; background: #5c5553; border: none; }
scale highlight { background: #F5E3DC; border: none; }
scale slider { min-width: 5px; min-height: 16px; margin: -7px; background: #F5E3DC; border: none; border-radius: 2px; box-shadow: none; }
"""

def window(name, layer, edges, margin):
    win = Gtk.Window()
    GtkLayerShell.init_for_window(win)
    GtkLayerShell.set_namespace(win, name)
    GtkLayerShell.set_layer(win, layer)
    for edge in edges:
        GtkLayerShell.set_anchor(win, edge, True)
        GtkLayerShell.set_margin(win, edge, margin)
    provider = Gtk.CssProvider()
    provider.load_from_data(CSS)
    Gtk.StyleContext.add_provider_for_screen(Gdk.Screen.get_default(), provider, 800)
    return win
