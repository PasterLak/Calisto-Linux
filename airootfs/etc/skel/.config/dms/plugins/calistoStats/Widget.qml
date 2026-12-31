import QtQuick
import Quickshell
import qs.Common
import qs.Services
import qs.Widgets
import "../calistoKit"

// Температура процессора и занятая память в гигабайтах. Щелчок открывает процессы
Pill {
    id: root
    readonly property real temp: DgopService.cpuTemperature
    readonly property string tempText: temp > 0 ? Math.round(temp) + "°" : "–"
    readonly property string memText: (Math.max(0, DgopService.totalMemoryKB / 1024 - DgopService.availableMemoryMB) / 1024).toFixed(1)

    Component.onCompleted: DgopService.addRef(["cpu", "memory", "system"])
    Component.onDestruction: DgopService.removeRef(["cpu", "memory", "system"])

    pillClickAction: () => Quickshell.execDetached(["calisto-tasks"])

    component Value: Row {
        property alias icon: glyph.name
        property alias text: label.text
        property color tint: Theme.widgetTextColor
        spacing: Theme.spacingXS
        DankIcon { id: glyph; size: root.iconSizeLarge; color: parent.tint; anchors.verticalCenter: parent.verticalCenter }
        StyledText { id: label; color: Theme.surfaceText; font.pixelSize: root.textSize; anchors.verticalCenter: parent.verticalCenter }
    }

    readonly property color tempColor: tone(temp > 85 ? "red" : temp > 70 ? "yellow" : "peach")
    horizontalBarPill: Component {
        Row {
            spacing: Theme.spacingM
            Value { icon: "thermostat"; text: root.tempText; tint: root.tempColor }
            Value { icon: "memory_alt"; text: root.memText; tint: root.tone("green") }
        }
    }
    verticalBarPill: Component {
        Column {
            spacing: Theme.spacingXS
            StyledText { text: root.tempText; color: root.tempColor; font.pixelSize: root.textSize }
            StyledText { text: root.memText; color: Theme.widgetTextColor; font.pixelSize: root.textSize }
        }
    }
    Binding {
        target: PopoutService.dankDashPopout; property: "popupWidth"
        value: PopoutService.dankDashPopout ? Math.round(PopoutService.dankDashPopout.panelWidthFor(6) * 0.84) : 0
        when: PopoutService.dankDashPopout !== null && !PopoutService.dankDashPopout.editMode
    }
}
