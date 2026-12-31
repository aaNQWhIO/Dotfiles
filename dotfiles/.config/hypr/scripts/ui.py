"""Общий стиль и layer-shell для панели и плеера."""
import gi
gi.require_version("Gtk", "3.0")
gi.require_version("GtkLayerShell", "0.1")
from gi.repository import Gtk, Gdk, GtkLayerShell

CSS = b"""
window { background: #F5E3DC; border: 1px solid #9E4A3A; border-radius: 6px; }
* { font-family: "JetBrainsMono Nerd Font"; font-size: 13px; color: #3D2B27; text-shadow: none; }
button { background: none; border: none; box-shadow: none; border-radius: 5px; padding: 6px 10px; }
button:hover { background: #E6CBBF; }
button.tile { background: #EDD6CD; padding: 8px 12px; }
button.tile.on { background: #DDB9AA; }
.dim { color: #8C7670; font-size: 12px; }
.icon { font-size: 17px; }
scale trough { min-height: 3px; background: #CBB3AA; border: none; }
scale highlight { background: #3D2B27; border: none; }
scale slider { min-width: 5px; min-height: 16px; margin: -7px; background: #3D2B27; border: none; border-radius: 2px; box-shadow: none; }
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
