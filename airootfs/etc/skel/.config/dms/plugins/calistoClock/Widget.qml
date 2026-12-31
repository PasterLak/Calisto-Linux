import QtQuick
import QtQuick.Shapes
import Quickshell
import qs.Common
import qs.Services

// Стеклянная карточка на столе: время, дата и три кольца. Двигать: правая кнопка мыши с удержанием
Item {
    id: root
    property var pluginService: null
    property string pluginId: ""
    property bool editMode: false
    property real widgetWidth: 340
    property real widgetHeight: 300
    property real minWidth: 260
    property real minHeight: 230
    readonly property real u: Math.min(width / 340, height / 300)

    Component.onCompleted: DgopService.addRef(["cpu", "memory", "system"])
    Component.onDestruction: DgopService.removeRef(["cpu", "memory", "system"])

    SystemClock { id: clock; precision: SystemClock.Minutes }

    // Числа берём раз в 12 с и загрузку округляем до 5 %: сама служба обновляется каждые 3 с, а любое изменение заново размывает стекло
    property int cpu: 0
    property int ram: 0
    property int temp: 0
    function sample() {
        cpu = Math.round(DgopService.cpuUsage / 5) * 5;
        ram = DgopService.totalMemoryKB > 0 ? Math.round(100 - DgopService.availableMemoryMB * 102400 / DgopService.totalMemoryKB) : 0;
        temp = Math.round(DgopService.cpuTemperature / 2) * 2;
    }
    Timer { interval: root.ram > 0 ? 12000 : 1500; running: true; repeat: true; triggeredOnStart: true; onTriggered: root.sample() }

    // Без анимации и только целые числа: каждый кадр здесь заново размывает стекло, в простое это съедало треть ядра
    component Ring: Item {
        id: ring
        property real value: 0
        property string label: ""
        property string text: ""
        property color tint: Theme.primary
        width: 78 * root.u
        height: 98 * root.u
        Shape {
            id: shape
            width: parent.width; height: parent.width
            preferredRendererType: Shape.CurveRenderer
            property real sweep: 270 * Math.max(0, Math.min(1, ring.value))
            ShapePath {
                strokeWidth: 7 * root.u; strokeColor: Qt.alpha(Theme.surfaceText, 0.13); fillColor: "transparent"; capStyle: ShapePath.RoundCap
                PathAngleArc { centerX: shape.width / 2; centerY: shape.width / 2; radiusX: shape.width / 2 - 6 * root.u; radiusY: radiusX; startAngle: 135; sweepAngle: 270 }
            }
            ShapePath {
                strokeWidth: 7 * root.u; strokeColor: ring.tint; fillColor: "transparent"; capStyle: ShapePath.RoundCap
                PathAngleArc { centerX: shape.width / 2; centerY: shape.width / 2; radiusX: shape.width / 2 - 6 * root.u; radiusY: radiusX; startAngle: 135; sweepAngle: Math.max(0.1, shape.sweep) }
            }
            Text { anchors.centerIn: parent; text: ring.text; color: Theme.surfaceText; font.family: "Adwaita Sans"; font.pixelSize: 16 * root.u; font.weight: Font.DemiBold }
        }
        Text { anchors.horizontalCenter: parent.horizontalCenter; anchors.bottom: parent.bottom; text: ring.label; color: Qt.alpha(Theme.surfaceText, 0.65); font.family: "Adwaita Sans"; font.pixelSize: 12 * root.u }
    }

    Rectangle {
        anchors.fill: parent
        radius: 28 * root.u
        color: Qt.alpha(Theme.surface, SettingsData.blurEnabled ? 0.42 : 1)      // низкая графика: без прозрачности
        border.width: root.editMode ? 2 : 1
        border.color: root.editMode ? Theme.primary : Qt.alpha(Theme.surfaceText, 0.14)

        Column {
            anchors.centerIn: parent
            spacing: 2 * root.u
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                textFormat: Text.StyledText
                text: Qt.formatDateTime(clock.date, "HH") + "<font color='" + Theme.primary + "'>:</font>" + Qt.formatDateTime(clock.date, "mm")
                color: Theme.surfaceText
                font.family: "Adwaita Sans"; font.pixelSize: 86 * root.u; font.weight: Font.Light
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: clock.date.toLocaleDateString(Qt.locale(), "dddd, d MMMM")
                color: Qt.alpha(Theme.surfaceText, 0.75)
                font.family: "Adwaita Sans"; font.pixelSize: 17 * root.u
            }
            Item { width: 1; height: 16 * root.u }
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 18 * root.u
                Ring { label: "CPU"; value: root.cpu / 100; text: root.cpu + "%"; tint: Theme.primary }
                Ring { label: "RAM"; value: root.ram / 100; text: root.ram + "%"; tint: Theme.secondary }
                Ring {
                    readonly property real t: root.temp
                    label: "Temp"; value: Math.round(t) / 100; text: t > 0 ? Math.round(t) + "°" : "–"
                    tint: t > 85 ? Theme.error : t > 70 ? Theme.warning : Theme.success
                }
            }
        }
    }
}
