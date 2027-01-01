"""Сообщает программам GTK 4 о низкой графике: ключ reduced-motion портала настроек. xdg-desktop-portal-gtk 1.15 его ещё не отдаёт.
По нему открытые окна сразу меняют прозрачный фон на сплошной (правило в ~/.config/gtk-4.0/apps.css) и отключают анимации."""
import json, pathlib
from gi.repository import Gio, GLib
FILE = pathlib.Path.home() / ".config/calisto/theme.json"; NS, KEY = "org.freedesktop.appearance", "reduced-motion"
XML = """<node><interface name="org.freedesktop.impl.portal.Settings">
<method name="ReadAll"><arg type="as" direction="in"/><arg type="a{sa{sv}}" direction="out"/></method>
<method name="Read"><arg type="s" direction="in"/><arg type="s" direction="in"/><arg type="v" direction="out"/></method>
<signal name="SettingChanged"><arg type="s"/><arg type="s"/><arg type="v"/></signal>
<property name="version" type="u" access="read"/></interface>
<interface name="org.freedesktop.impl.portal.Wallpaper"><method name="SetWallpaperURI">
<arg type="o" direction="in"/><arg type="s" direction="in"/><arg type="s" direction="in"/><arg type="s" direction="in"/><arg type="a{sv}" direction="in"/><arg type="u" direction="out"/>
</method></interface></node>"""

class LowPortal:
    def __init__(self):
        self.bus = None; self.value = self.read()
        self.watch = Gio.File.new_for_path(str(FILE)).monitor_file(Gio.FileMonitorFlags.WATCH_MOVES); self.watch.connect("changed", self.changed)
        Gio.bus_own_name(Gio.BusType.SESSION, "org.freedesktop.impl.portal.desktop.calisto", Gio.BusNameOwnerFlags.NONE, self.export, None, None)

    def read(self):
        try: return int(json.loads(FILE.read_text()).get("effects") == "off")
        except (OSError, ValueError, AttributeError): return 0

    def export(self, bus, _):
        self.bus = bus
        settings, wallpaper = Gio.DBusNodeInfo.new_for_xml(XML).interfaces
        bus.register_object("/org/freedesktop/portal/desktop", settings, self.call, lambda *_: GLib.Variant("u", 1), None)
        bus.register_object("/org/freedesktop/portal/desktop", wallpaper, self.wallpaper, None, None)

    def wallpaper(self, bus, sender, path, iface, method, args, inv):
        def done(p, res):
            try: ok = p.wait_check_finish(res)
            except GLib.Error: ok = False
            inv.return_value(GLib.Variant("(u)", (0 if ok else 2,)))
        name = Gio.File.new_for_uri(args.unpack()[3]).get_path()
        try: Gio.Subprocess.new(["calisto-wallpaper", name or "-"], Gio.SubprocessFlags.STDOUT_SILENCE).wait_check_async(None, done)
        except GLib.Error: inv.return_value(GLib.Variant("(u)", (2,)))

    def call(self, bus, sender, path, iface, method, args, inv):
        v = GLib.Variant("u", self.value); a = args.unpack()
        if method == "Read":
            if a == (NS, KEY): inv.return_value(GLib.Variant("(v)", (v,)))
            else: inv.return_dbus_error("org.freedesktop.portal.Error.NotFound", "Requested setting not found")
        else:
            want = not a[0] or any(n in ("", NS) or (n.endswith("*") and NS.startswith(n[:-1])) for n in a[0])
            inv.return_value(GLib.Variant("(a{sa{sv}})", ({NS: {KEY: v}} if want else {},)))

    def changed(self, *_):
        new = self.read()
        if new == self.value: return
        self.value = new
        if self.bus: self.bus.emit_signal(None, "/org/freedesktop/portal/desktop", "org.freedesktop.impl.portal.Settings", "SettingChanged", GLib.Variant("(ssv)", (NS, KEY, GLib.Variant("u", new))))
