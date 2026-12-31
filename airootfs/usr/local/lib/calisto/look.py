import json, pathlib
from gi.repository import Adw, Gio

FILE = pathlib.Path.home() / ".config/calisto/theme.json"
keep = []

def light():
    try: return bool(json.loads(FILE.read_text()).get("light"))
    except (OSError, ValueError, AttributeError): return False

def follow():
    m = Adw.StyleManager.get_default()
    apply = lambda *_: m.set_color_scheme(Adw.ColorScheme.FORCE_LIGHT if light() else Adw.ColorScheme.FORCE_DARK)
    apply(); w = Gio.File.new_for_path(str(FILE)).monitor_file(Gio.FileMonitorFlags.WATCH_MOVES); w.connect("changed", apply); keep.append(w)
