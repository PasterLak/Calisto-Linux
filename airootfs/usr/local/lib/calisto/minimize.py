# Кнопка «свернуть» в своих окнах. Hyprland не объявляет, что умеет сворачивать (GTK отключает кнопку), и запрос программы пропускает.
# Поэтому ближе к кнопке кладём своё действие с тем же именем: оно прячет окно так же, как Super+M и кнопка в полосе hyprbars.
import subprocess
from gi.repository import Gio
MOVE = 'hl.dsp.window.move({ workspace = "special:minimized", follow = false })'
def enable(app):
    def added(_, w):      # сразу, пока заголовка с кнопкой ещё нет: добавленное позже действие кнопка замечает не всегда
        group = Gio.SimpleActionGroup(); act = Gio.SimpleAction(name="minimize"); group.add_action(act)
        act.connect("activate", lambda *_: subprocess.Popen(["hyprctl", "dispatch", MOVE], stdout=subprocess.DEVNULL))
        if w.get_child(): w.get_child().insert_action_group("window", group)
    app.connect("window-added", added)
