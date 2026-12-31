import QtQuick
import Quickshell
import Quickshell.Io
import qs.Common
import qs.Widgets
import qs.Modules.Plugins

// Основа кнопок панели Calisto: значок своего цвета и подпись. Цвета пишет calisto-theme в ~/.config/calisto/panel.json
PluginComponent {
    id: root
    property string glyph: ""
    property string label: ""
    property string tint: "accent"
    property bool filled: false
    property bool badge: false
    property var popoutService: null
    property var palette: ({})
    readonly property color glyphColor: tone(tint)

    function tone(name) {
        return palette[name] ?? (name === "red" ? Theme.error : Theme.widgetIconColor);
    }

    // Окна оболочки создаются при первом открытии: сначала включаем загрузчик, потом открываем
    function openPopout(loader, toggle, args) {
        if (!popoutService)
            return;
        const l = popoutService[loader];
        if (l)
            l.active = true;
        Qt.callLater(() => popoutService[toggle](...args));
    }

    FileView {
        path: Quickshell.env("HOME") + "/.config/calisto/panel.json"
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            try {
                root.palette = JSON.parse(text());
            } catch (e) {}
        }
    }

    horizontalBarPill: Component {
        Row {
            spacing: Theme.spacingXS
            Item {
                width: icon.width
                height: icon.height
                anchors.verticalCenter: parent.verticalCenter
                DankIcon {
                    id: icon
                    name: root.glyph
                    filled: root.filled
                    size: root.iconSizeLarge
                    color: drop.containsDrag ? root.tone("accent") : root.glyphColor
                    scale: drop.containsDrag ? 1.35 : 1
                }
                // Файлы мышкой: у оболочки приём есть только в её собственной кнопке. Поля: вся кнопка, а не один значок
                DropArea {
                    id: drop
                    enabled: root.pillDropAction !== null
                    anchors.fill: parent
                    anchors.margins: -9
                    onDropped: d => root.pillDropAction(d)
                }
                Rectangle {
                    visible: root.badge
                    width: 7
                    height: 7
                    radius: 4
                    color: root.tone("red")
                    anchors { right: parent.right; top: parent.top }
                }
            }
            StyledText {
                visible: root.label !== ""
                text: root.label
                color: Theme.surfaceText
                font.pixelSize: root.textSize
                anchors.verticalCenter: parent.verticalCenter
            }
        }
    }
    verticalBarPill: Component {
        DankIcon {
            name: root.glyph
            filled: root.filled
            size: root.iconSizeLarge
            color: root.glyphColor
        }
    }
}
