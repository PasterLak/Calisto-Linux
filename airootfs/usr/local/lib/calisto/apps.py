#!/usr/bin/env python3
"""Меню программ Calisto: сетка иконок с поиском и папками. Иконка тащится мышкой: на край другой иконки меняет порядок, на середину собирает папку.
Живёт в фоне, повторный запуск открывает и закрывает окно. Порядок и папки хранит applayout.py в ~/.config/calisto/apps.json."""
import os, pathlib, shutil, sys
os.environ["GSK_RENDERER"] = "cairo"      # простому окну OpenGL не нужен: открывается в разы быстрее и меньше памяти
import gi
gi.require_version("Gtk", "4.0"); gi.require_version("Adw", "1")
from gi.repository import Adw, Gdk, Gio, GLib, GObject, Gtk, Pango
sys.path.insert(0, "/usr/local/lib/calisto"); sys.dont_write_bytecode = True
from applayout import Layout
from lowportal import LowPortal

STORE = pathlib.Path.home() / ".config/calisto/apps.json"
FIRST = ["firefox", "org.gnome.Nautilus", "kitty", "io.github.kolunmi.Bazaar", "org.calisto.welcome", "calisto-update"]
CLUTTER = {"avahi-discover", "bssh", "bvnc", "lstopo", "qv4l2", "qvidcap", "qt6ct", "qt5ct", "cups", "pcmanfm-qt", "pcmanfm-qt-desktop-pref", "org.gnome.Extensions", "rofi", "xgps", "xgpsspeed", "electron", "jconsole-java-openjdk", "cmake-gui", "assistant", "designer", "linguist", "qdbusviewer", "tuned-gui", "org.gnome.Loupe", "mpv"}
T = {
 "de": dict(find="Programme suchen", desk="Auf den Schreibtisch", hide="Ausblenden", hidden="Ausgeblendete zeigen", show="Wieder anzeigen", new="Neuer Ordner", name="Ordner", to="In den Ordner", out="Aus dem Ordner nehmen", open="Öffnen", rename="Umbenennen", drop="Ordner auflösen", back="Zurück"),
 "ru": dict(find="Поиск программ", desk="На рабочий стол", hide="Скрыть", hidden="Показать скрытые", show="Вернуть в список", new="Новая папка", name="Папка", to="В папку", out="Убрать из папки", open="Открыть", rename="Переименовать", drop="Разобрать папку", back="Назад"),
 "en": dict(find="Search apps", desk="Add to desktop", hide="Hide", hidden="Show hidden apps", show="Show again", new="New folder", name="Folder", to="Move to", out="Remove from folder", open="Open", rename="Rename", drop="Ungroup folder", back="Back"),
}
t = T.get((os.environ.get("LANG") or "en")[:2], T["en"])
CSS = """
.apps { padding: 22px 26px; }
.apps searchbar, .apps scrolledwindow, .apps flowbox { background: none; }
.apps entry.search, .apps entry.name { min-height: 42px; border-radius: 14px; font-size: 15px; }
.apps entry.search { margin: 0 180px; }
.apps entry.name { font-weight: bold; }
.apps button.back { border-radius: 14px; padding: 0 16px; min-height: 42px; }
.apps button.back.into { background: alpha(@accent_color, .45); }
.apps flowboxchild { border-radius: 18px; padding: 12px 4px; border: 2px solid transparent; }
.apps flowboxchild:hover { background: alpha(currentColor, .08); }
.apps flowboxchild:selected { background: alpha(@accent_color, .28); }
.apps flowboxchild.off { opacity: .45; }
.apps flowboxchild.dragged { opacity: .3; }
.apps flowboxchild.into { background: alpha(@accent_color, .30); border-color: @accent_color; }
.apps flowboxchild.before { border-left-color: @accent_color; border-radius: 4px; }
.apps flowboxchild.after { border-right-color: @accent_color; border-radius: 4px; }
.apps .folder { background: alpha(currentColor, .10); border-radius: 16px; padding: 7px; min-width: 50px; min-height: 50px; }
popover.appmenu > contents { border-radius: 14px; padding: 6px; }
popover.appmenu button { border-radius: 9px; padding: 6px 14px; font-weight: normal; }
popover.appmenu separator { margin: 4px 10px; }
"""
MARKS = ("into", "before", "after")

def follow_theme():
    """Перекрашивает открытое окно, когда calisto-theme меняет цвета."""
    f = Gio.File.new_for_path(str(pathlib.Path.home() / ".config/gtk-4.0/colors.css")); p = Gtk.CssProvider()
    Gtk.StyleContext.add_provider_for_display(Gdk.Display.get_default(), p, 850)
    load = lambda: f.query_exists() and p.load_from_file(f); load()
    m = f.monitor_file(Gio.FileMonitorFlags.WATCH_MOVES); m.connect("changed", lambda *_: load()); return m

class Apps(Adw.Application):
    def __init__(self):
        super().__init__(application_id="org.calisto.apps"); self.win = None; self.all = False; self.folder = None; self.pending = 0; self.shown = None; self.drag = 0; self.left = 0

    def do_startup(self):
        Adw.Application.do_startup(self); self.hold(); self.l = Layout(STORE, FIRST)
        self.monitor = Gio.AppInfoMonitor.get(); self.monitor.connect("changed", self.changed); self.build(); self.portal = LowPortal()

    def changed(self, *_):          # при установке программ сигналов много, обновляем один раз
        if self.pending: GLib.source_remove(self.pending)
        self.pending = GLib.timeout_add(400, self.reload)

    def is_off(self, i): return i in self.l.off or (i in CLUTTER and i not in self.l.on)

    def build(self):
        css = Gtk.CssProvider(); css.load_from_string(CSS); Gtk.StyleContext.add_provider_for_display(Gdk.Display.get_default(), css, 900)
        self.theme = follow_theme()
        w = self.win = Adw.ApplicationWindow(application=self, title="Apps", default_width=1040, default_height=min(680, Gdk.Display.get_default().get_monitors()[0].get_geometry().height - 100), resizable=False, decorated=False)      # без рамки GTK: её поля под тень сдвигали окно сразу после открытия
        self.entry = Gtk.SearchEntry(placeholder_text=t["find"]); self.entry.add_css_class("search")
        self.back = Gtk.Button(child=Adw.ButtonContent(icon_name="go-previous-symbolic", label=t["back"])); self.back.add_css_class("back"); self.back.connect("clicked", lambda *_: self.show(None))
        self.name = Gtk.Entry(hexpand=True, max_length=40); self.name.add_css_class("name"); self.name.connect("changed", self.rename); self.name.connect("activate", lambda *_: self.show(None))
        d = Gtk.DropTarget.new(GObject.TYPE_STRING, Gdk.DragAction.MOVE); self.back.add_controller(d)      # на «Назад» программу можно вынести из папки
        d.connect("enter", lambda *_: (self.back.add_css_class("into"), Gdk.DragAction.MOVE)[1]); d.connect("leave", lambda *_: self.back.remove_css_class("into"))
        d.connect("drop", lambda _, i, x, y: self.done(self.l.out(i)))
        bar = Gtk.Box(spacing=12); bar.append(self.back); bar.append(self.name)
        self.top = Gtk.Stack(margin_bottom=14, vhomogeneous=True); self.top.add_named(self.entry, "find"); self.top.add_named(bar, "folder")
        self.flow = Gtk.FlowBox(homogeneous=True, min_children_per_line=7, max_children_per_line=7, valign=Gtk.Align.START, row_spacing=6, column_spacing=6, activate_on_single_click=True)
        self.flow.connect("child-activated", self.launch)
        box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL); box.add_css_class("apps"); box.append(self.top)
        box.append(Gtk.ScrolledWindow(child=self.flow, vexpand=True, hscrollbar_policy=Gtk.PolicyType.NEVER)); w.set_content(box)
        self.entry.set_key_capture_widget(w); self.entry.connect("search-changed", lambda *_: self.searching())
        self.entry.connect("activate", lambda *_: self.launch(None, self.pick()))
        k = Gtk.EventControllerKey(propagation_phase=Gtk.PropagationPhase.CAPTURE); k.connect("key-pressed", lambda c, v, *_: v == Gdk.KEY_Escape and self.escape()); w.add_controller(k)
        # Клик мимо окна закрывает его. Во время перетаскивания фокус тоже уходит, тогда окно остаётся (self.drag)
        w.connect("notify::is-active", lambda *_: w.is_active() or GLib.timeout_add(120, self.leave))
        w.connect("close-request", lambda *_: self.hide() or True)
        self.icons = {}; self.theme_icons = Gtk.IconTheme.get_for_display(Gdk.Display.get_default()); self.theme_icons.connect("changed", lambda *_: (self.icons.clear(), GLib.idle_add(self.reload)))
        self.reload(); GLib.idle_add(lambda: w.realize() or False)      # всё тяжёлое заранее, чтобы первое открытие было быстрым

    def hide(self):                 # к следующему открытию окно уже в исходном виде
        self.win.set_visible(False); self.entry.set_text(""); self.show(None); self.flow.unselect_all()

    def leave(self):
        if self.win.is_visible() and not self.win.is_active() and not self.drag: self.left = GLib.get_monotonic_time(); self.hide()
        return False

    def dropped(self): self.drag -= 1; self.leave(); return False

    def refocus(self):              # иконку бросили на стол: клавиатура ушла к слою со значками, забираем обратно
        if self.win.is_visible(): Gio.Subprocess.new(["hyprctl", "dispatch", 'hl.dsp.focus({ window = "class:^(org.calisto.apps)$" })'], Gio.SubprocessFlags.STDOUT_SILENCE)
        return False

    def escape(self):
        self.show(None) if self.folder else self.hide(); return True

    def reload(self):
        self.pending = 0; self.icons.clear(); self.apps = {a.get_id().removesuffix(".desktop"): a for a in Gio.AppInfo.get_all() if a.should_show()}
        if self.l.sync(sorted(self.apps, key=lambda i: self.apps[i].get_display_name().lower())): self.l.save()
        self.fill(); return False

    def show(self, f):
        self.folder = f
        if f: self.name.set_text(self.l.folders[f]["name"])
        self.top.set_visible_child_name("folder" if f else "find"); self.entry.set_key_capture_widget(None if f else self.win); self.fill(False)
        if not f: self.entry.grab_focus()

    def rename(self, _):
        if self.folder and self.name.get_text().strip(): self.l.folders[self.folder]["name"] = self.name.get_text().strip(); self.l.save()

    def done(self, ok):             # после любой перестановки: сохранить и перерисовать
        if ok:
            self.l.save()
            if self.folder and self.folder not in self.l.folders: GLib.idle_add(self.show, None)
            else: GLib.idle_add(self.fill)
        return bool(ok)

    def visible(self, ids): return [i for i in ids if i in self.apps and (self.all or not self.is_off(i))]

    def fill(self, force=True):     # без force только если изменилось то, что показываем
        self.query = self.entry.get_text().lower().split() if not self.folder else []; key = (self.folder, tuple(self.query), self.all)
        if not force and key == self.shown: return
        self.shown = key; self.flow.remove_all()
        if self.query: ids = [i for i in self.apps if all(w in self.text(i) for w in self.query)]; q = self.entry.get_text().lower(); ids.sort(key=lambda i: (not self.apps[i].get_display_name().lower().startswith(q), self.apps[i].get_display_name().lower()))
        elif self.folder: ids = self.visible(self.l.folders[self.folder]["apps"])
        else: ids = [i for i in self.l.order if i in self.l.folders or self.visible([i])]
        for i in ids: self.flow.append(self.tile(i))

    def text(self, i):
        a = self.apps[i]; return " ".join(filter(None, [a.get_display_name(), a.get_generic_name(), i, a.get_executable(), " ".join(a.get_keywords() or [])])).lower()

    def image(self, i, size):
        k = (i, size)
        if k not in self.icons: self.icons[k] = self.theme_icons.lookup_by_gicon(self.apps[i].get_icon() or Gio.ThemedIcon.new("application-x-executable"), size, self.win.get_scale_factor(), Gtk.TextDirection.NONE, Gtk.IconLookupFlags.PRELOAD)
        img = Gtk.Image.new_from_paintable(self.icons[k]); img.set_pixel_size(size); return img

    def tile(self, i):
        b = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=8); f = self.l.folders.get(i)
        if f:
            pic = Gtk.Grid(row_spacing=4, column_spacing=4, halign=Gtk.Align.CENTER); pic.add_css_class("folder")
            for n, x in enumerate(self.visible(f["apps"])[:4]): pic.attach(self.image(x, 23), n % 2, n // 2, 1, 1)
        else: pic = self.image(i, 64)
        b.append(pic); b.append(Gtk.Label(label=f["name"] if f else self.apps[i].get_display_name(), ellipsize=Pango.EllipsizeMode.END, max_width_chars=14, justify=Gtk.Justification.CENTER))
        c = Gtk.FlowBoxChild(child=b, tooltip_text=None if f else self.apps[i].get_description()); c.id = i
        if not f and self.is_off(i): c.add_css_class("off")
        g = Gtk.GestureClick(button=3); g.connect("pressed", lambda *_: self.menu(c)); c.add_controller(g)
        if self.query: return c     # в результатах поиска порядок не меняется
        d = Gtk.DragSource(actions=Gdk.DragAction.MOVE); d.connect("prepare", lambda s, x, y: Gdk.ContentProvider.new_for_value(i))
        d.connect("drag-begin", lambda s, _: (setattr(self, "drag", self.drag + 1), s.set_icon(Gtk.WidgetPaintable.new(pic), 32, 32), c.add_css_class("dragged"))); d.connect("drag-end", lambda *_: (c.remove_css_class("dragged"), GLib.timeout_add(120, self.refocus), GLib.timeout_add(700, self.dropped))); c.add_controller(d)
        o = Gtk.DropTarget.new(GObject.TYPE_STRING, Gdk.DragAction.MOVE); o.set_preload(True); c.add_controller(o)
        def mark(kind):
            for m in MARKS: (c.add_css_class if m == kind else c.remove_css_class)(m)
        def zone(x):                # середина: в папку, края: рядом
            v = o.get_value(); moved = v if isinstance(v, str) else None; part = x / max(1, c.get_width())
            if moved == i: return None
            if not self.folder and moved not in self.l.folders and .28 < part < .72: return "into"
            return "after" if part > .5 else "before"
        def motion(_, x, y): z = zone(x); mark(z); return Gdk.DragAction.MOVE if z else 0
        def drop(_, moved, x, y):
            z = zone(x); mark(None)
            if not z or self.l.place(moved) is None: return False
            return self.done(self.l.into(moved, i, t["name"]) if z == "into" else self.l.move(moved, i, z == "after"))
        o.connect("enter", motion); o.connect("motion", motion); o.connect("leave", lambda *_: mark(None)); o.connect("drop", drop)
        return c

    def searching(self):
        if self.folder: return
        self.fill(False); self.pick()

    def pick(self):
        self.flow.unselect_all(); c = self.flow.get_child_at_index(0) if self.query else None
        if c: self.flow.select_child(c)
        return c

    def menu(self, c):
        p = Gtk.Popover(has_arrow=False); p.add_css_class("appmenu"); p.set_parent(c); b = Gtk.Box(orientation=Gtk.Orientation.VERTICAL); p.set_child(b); i = c.id
        def item(text, f):
            w = Gtk.Button(label=text, has_frame=False); w.get_child().set_xalign(0); w.connect("clicked", lambda *_: (p.popdown(), f())); b.append(w)
        line = lambda: b.append(Gtk.Separator())
        if i in self.l.folders:
            item(t["open"], lambda: self.show(i)); item(t["rename"], lambda: (self.show(i), self.name.grab_focus())); item(t["drop"], lambda: self.done(self.l.dissolve(i) or True))
        else:
            inside = next((k for k, x in self.l.folders.items() if i in x["apps"]), None)
            item(t["desk"], lambda: self.to_desktop(self.apps[i])); item(t["show"] if self.is_off(i) else t["hide"], lambda: self.toggle(i)); line()
            if inside: item(t["out"], lambda: self.done(self.l.out(i)))
            else: item(t["new"], lambda: (self.done(self.l.new_folder(t["name"], i)), GLib.idle_add(self.edit, i)))
            for k, x in self.l.folders.items():
                if k != inside: item(f"{t['to']}: {x['name']}", lambda k=k: self.done(self.l.into(i, k, "")))
        line(); item(("✓ " if self.all else "") + t["hidden"], lambda: (setattr(self, "all", not self.all), self.fill()))
        p.connect("closed", lambda *_: GLib.idle_add(p.unparent)); p.popup()

    def edit(self, i):              # новая папка сразу открывается, имя можно печатать
        self.show(next(k for k, x in self.l.folders.items() if i in x["apps"])); self.name.grab_focus()

    def toggle(self, i):
        if self.is_off(i): self.l.off.discard(i); self.l.on.add(i)
        else: self.l.off.add(i); self.l.on.discard(i)
        self.done(True)

    def to_desktop(self, a):
        d = GLib.get_user_special_dir(GLib.UserDirectory.DIRECTORY_DESKTOP); f = os.path.join(d, os.path.basename(a.get_filename()))
        shutil.copy(a.get_filename(), f); os.chmod(f, 0o755)
        Gio.Subprocess.new(["gio", "set", f, "metadata::trust", "true"], Gio.SubprocessFlags.NONE)

    def launch(self, _, c):
        if not c: return
        if c.id in self.l.folders: return self.show(c.id)
        x = Gdk.Display.get_default().get_app_launch_context(); x.unsetenv("GSK_RENDERER")      # сами программы рисуют как обычно
        self.hide(); self.apps[c.id].launch([], x)

    def do_activate(self):
        if self.win.is_visible(): return self.hide()
        if GLib.get_monotonic_time() - self.left < 350000: return      # клик по кнопке на панели уже закрыл окно потерей фокуса
        self.win.present(); self.entry.grab_focus()

if __name__ == "__main__": Apps().run(["calisto-apps"] + sys.argv[1:])
