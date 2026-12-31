import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets
import qs.Common
import qs.Services
import qs.Widgets
import qs.Modules.Plugins

PluginComponent {
    id: root
    property bool active: false
    property bool spread: false
    property int chosen: -1
    property var cells: []
    property var target: null
    property string wanted: ""
    readonly property int pace: Math.min(260, Theme.mediumDuration)
    readonly property string none: ({ "de": "Keine offenen Fenster", "ru": "Нет открытых окон" })[Qt.locale().name.substring(0, 2)] ?? "No open windows"

    function show() {
        if (active && spread)
            return;
        leave.stop();
        const name = Hyprland.focusedMonitor?.name;
        target = Quickshell.screens.find(s => s.name === name) ?? Quickshell.screens[0];
        chosen = -1;
        wanted = "";
        raise.stop();
        Hyprland.refreshToplevels();
        ready.restart();
    }

    function hide() {
        if (!active)
            return;
        spread = false;
        leave.restart();
    }

    function pick(cell) {
        wanted = cell.top.address;
        hide();
    }

    function arrange() {
        const W = target.width, H = target.height, gap = 28, label = 34, topEdge = 56, side = 40;
        const mon = Hyprland.focusedMonitor;
        const ox = mon?.x ?? 0, oy = mon?.y ?? 0, here = mon?.activeWorkspace?.id ?? 1;
        const list = Hyprland.toplevels.values.filter(t => t.wayland && (t.workspace?.id ?? 0) > 0 && t.lastIpcObject?.size && t.lastIpcObject.class !== "org.calisto.apps").map(t => {
            const o = t.lastIpcObject;
            return { top: t, desk: t.workspace.id, here: t.workspace.id === here, x: o.at[0] - ox, y: o.at[1] - oy, w: Math.max(80, o.size[0]), h: Math.max(60, o.size[1]) };
        });
        list.sort((a, b) => a.desk - b.desk || (a.y + a.h / 2) - (b.y + b.h / 2) || a.x - b.x);
        let best = null;
        for (let rows = 1; rows <= list.length; rows++) {
            const per = Math.ceil(list.length / rows), split = [];
            for (let i = 0; i < list.length; i += per)
                split.push(list.slice(i, i + per));
            let scale = 0.85;
            for (const r of split)
                scale = Math.min(scale, (W - side * 2 - gap * (r.length - 1)) / r.reduce((s, c) => s + c.w, 0));
            scale = Math.min(scale, (H - topEdge - side - (gap + label) * split.length) / split.reduce((s, r) => s + Math.max(...r.map(c => c.h)), 0));
            if (!best || scale > best.scale)
                best = { scale, split };
        }
        if (best) {
            const s = best.scale, high = best.split.map(r => Math.max(...r.map(c => c.h)) * s);
            let y = topEdge + (H - topEdge - side - high.reduce((a, b) => a + b, 0) - (gap + label) * high.length) / 2;
            best.split.forEach((r, i) => {
                r.sort((a, b) => a.desk - b.desk || a.x - b.x);
                let x = (W - r.reduce((a, c) => a + c.w * s, 0) - gap * (r.length - 1)) / 2;
                for (const c of r) {
                    c.tx = x;
                    c.ty = y + (high[i] - c.h * s) / 2;
                    c.tw = c.w * s;
                    c.th = c.h * s;
                    x += c.tw + gap;
                }
                y += high[i] + gap + label;
            });
        }
        cells = best ? [].concat(...best.split) : [];
    }

    Timer {
        id: ready
        interval: 40
        onTriggered: {
            root.arrange();
            root.active = true;
            unfold.restart();
        }
    }
    Timer { id: unfold; interval: 50; onTriggered: root.spread = true }
    Timer {
        id: leave
        interval: root.pace + 20
        onTriggered: {
            root.active = false;
            root.cells = [];
            if (root.wanted)
                raise.restart();
        }
    }
    Timer {
        id: raise
        interval: 60
        onTriggered: {
            const w = `address:0x${root.wanted}`;
            root.wanted = "";
            Quickshell.execDetached(["sh", "-c", `hyprctl dispatch 'hl.dsp.focus({ window = "${w}" })'; hyprctl dispatch 'hl.dsp.window.alter_zorder({ mode = "top", window = "${w}" })'`]);
        }
    }

    IpcHandler {
        target: "calisto-windows"
        function open(): string { root.show(); return "OK"; }
        function close(): string { root.hide(); return "OK"; }
        function toggle(): string { root.active ? root.hide() : root.show(); return "OK"; }
        function down(): string {
            if (root.active)
                root.hide();
            else
                Quickshell.execDetached(["calisto-apps"]);
            return "OK";
        }
    }

    Loader {
        active: root.active
        sourceComponent: PanelWindow {
            screen: root.target
            anchors { left: true; right: true; top: true; bottom: true }
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.namespace: "dms:calisto-windows"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

            Rectangle {
                anchors.fill: parent
                color: Qt.alpha(Theme.surface, 0.42)
                opacity: root.spread ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: root.pace; easing.type: Easing.OutCubic } }
            }

            Item {
                anchors.fill: parent
                focus: true
                Component.onCompleted: forceActiveFocus()
                Keys.onPressed: e => {
                    const n = root.cells.length;
                    if (e.key === Qt.Key_Escape)
                        root.hide();
                    else if (n && (e.key === Qt.Key_Right || e.key === Qt.Key_Down || e.key === Qt.Key_Tab))
                        root.chosen = (root.chosen + 1) % n;
                    else if (n && (e.key === Qt.Key_Left || e.key === Qt.Key_Up || e.key === Qt.Key_Backtab))
                        root.chosen = (root.chosen + n - (root.chosen < 0 ? 0 : 1)) % n;
                    else if (root.chosen >= 0 && (e.key === Qt.Key_Return || e.key === Qt.Key_Enter || e.key === Qt.Key_Space))
                        root.pick(root.cells[root.chosen]);
                    else
                        return;
                    e.accepted = true;
                }

                MouseArea { anchors.fill: parent; onClicked: root.hide() }

                StyledText {
                    anchors.centerIn: parent
                    visible: root.cells.length === 0
                    text: root.none
                    color: Theme.surfaceText
                    font.pixelSize: 20
                }

                Repeater {
                    model: root.cells
                    delegate: Item {
                        id: cell
                        required property var modelData
                        required property int index
                        readonly property bool out: root.spread || !modelData.here
                        readonly property bool lit: root.chosen === index
                        x: out ? modelData.tx : modelData.x
                        y: out ? modelData.ty : modelData.y
                        width: out ? modelData.tw : modelData.w
                        height: out ? modelData.th : modelData.h
                        opacity: modelData.here || root.spread ? 1 : 0
                        Behavior on x { NumberAnimation { duration: root.pace; easing.type: Easing.OutCubic } }
                        Behavior on y { NumberAnimation { duration: root.pace; easing.type: Easing.OutCubic } }
                        Behavior on width { NumberAnimation { duration: root.pace; easing.type: Easing.OutCubic } }
                        Behavior on height { NumberAnimation { duration: root.pace; easing.type: Easing.OutCubic } }
                        Behavior on opacity { NumberAnimation { duration: root.pace } }

                        ClippingRectangle {
                            anchors.fill: parent
                            radius: 12
                            color: Theme.surfaceContainer
                            ScreencopyView {
                                anchors.fill: parent
                                captureSource: cell.modelData.top?.wayland ?? null
                                live: true
                            }
                        }
                        Rectangle {
                            anchors.fill: parent
                            radius: 12
                            color: "transparent"
                            border.width: 1
                            border.color: Qt.alpha(Theme.surfaceText, 0.22)
                        }
                        Rectangle {
                            anchors { fill: parent; margins: -4 }
                            radius: 14
                            color: "transparent"
                            border.width: 3
                            border.color: Theme.primary
                            visible: cell.lit && root.spread
                        }
                        Rectangle {
                            anchors { top: parent.bottom; topMargin: 8; horizontalCenter: parent.horizontalCenter }
                            width: Math.min(cell.width, name.implicitWidth + 24)
                            height: 26
                            radius: 13
                            color: Qt.alpha(Theme.surfaceContainer, 0.85)
                            opacity: root.spread ? 1 : 0
                            StyledText {
                                id: name
                                anchors { fill: parent; leftMargin: 12; rightMargin: 12 }
                                verticalAlignment: Text.AlignVCenter
                                text: (cell.modelData.here ? "" : cell.modelData.desk + " · ") + (cell.modelData.top?.title ?? "")
                                elide: Text.ElideRight
                                color: Theme.surfaceText
                                font.pixelSize: Theme.fontSizeSmall
                            }
                        }
                        MouseArea {
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onPositionChanged: root.chosen = cell.index
                            onClicked: root.pick(cell.modelData)
                        }
                    }
                }
            }
        }
    }
}
