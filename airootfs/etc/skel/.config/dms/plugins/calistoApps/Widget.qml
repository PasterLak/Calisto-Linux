import QtQuick
import Quickshell
import qs.Common
import qs.Widgets
import qs.Modules.Plugins

// Кнопка меню программ: левый щелчок открывает сетку иконок, правый быстрый поиск
PluginComponent {
    id: root
    pillClickAction: () => Quickshell.execDetached(["calisto-apps"])
    pillRightClickAction: () => Quickshell.execDetached(["dms", "ipc", "call", "spotlight", "toggle"])

    horizontalBarPill: Component {
        DankIcon {
            name: "apps"
            size: Theme.iconSize - 2
            color: Theme.primary
        }
    }
    verticalBarPill: horizontalBarPill
}
