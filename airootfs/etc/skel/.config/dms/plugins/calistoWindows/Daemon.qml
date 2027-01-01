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
    property var held: null
    property int over: 0
    readonly property int here: Hyprland.focusedMonitor?.activeWorkspace?.id ?? 1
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
        const W = target.width, H = target.height, gap = 28, label = 34, topEdge = 168, side = 40;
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

    function run(code) {
        Quickshell.execDetached(["hyprctl", "dispatch", code]);
    }

    function visit(desk) {
        wanted = "";
        run(`hl.dsp.focus({ workspace = "${desk}" })`);
        hide();
    }

    function send(cell, desk) {
        run(`hl.dsp.window.move({ workspace = "${desk}", follow = false, window = "address:0x${cell.top.address}" })`);
        again.restart();
    }

    function shut(cell) {
        run(`hl.dsp.window.close({ window = "address:0x${cell.top.address}" })`);
    }

    Connections {
        target: Hyprland.toplevels
        enabled: root.active
        function onValuesChanged() { again.restart(); }
    }
    Timer {
        id: again
        interval: 120
        onTriggered: {
            Hyprland.refreshToplevels();
            redo.restart();
        }
    }
    Timer {
        id: redo
        interval: 60
        onTriggered: {
            if (!root.active || !root.spread || root.held)
                return;
            root.chosen = -1;
            root.arrange();
        }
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
                    else if (e.key >= Qt.Key_1 && e.key <= Qt.Key_3)
                        root.visit(e.key - Qt.Key_0);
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

                Row {
                    id: desks
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: root.spread ? 18 : -height
                    spacing: 18
                    opacity: root.spread ? 1 : 0
                    Behavior on y { NumberAnimation { duration: root.pace; easing.type: Easing.OutCubic } }
                    Behavior on opacity { NumberAnimation { duration: root.pace } }
                    Repeater {
                        model: 3
                        delegate: Rectangle {
                            id: desk
                            required property int index
                            readonly property int number: index + 1
                            readonly property real ratio: height / (root.target?.height ?? 1)
                            height: 116
                            width: Math.round(height * (root.target?.width ?? 16) / (root.target?.height ?? 9))
                            radius: 12
                            clip: true
                            color: Qt.alpha(Theme.surfaceContainer, 0.7)
                            StyledText {
                                anchors.centerIn: parent
                                text: desk.number
                                color: Qt.alpha(Theme.surfaceText, 0.55)
                                font.pixelSize: 26
                            }
                            Repeater {
                                model: root.cells.filter(c => c.desk === desk.number)
                                delegate: ClippingRectangle {
                                    id: mini
                                    required property var modelData
                                    x: modelData.x * desk.ratio
                                    y: modelData.y * desk.ratio
                                    width: modelData.w * desk.ratio
                                    height: modelData.h * desk.ratio
                                    radius: 4
                                    color: Theme.surfaceContainerHigh
                                    border.width: 1
                                    border.color: Qt.alpha(Theme.surfaceText, 0.3)
                                    ScreencopyView {
                                        anchors.fill: parent
                                        captureSource: mini.modelData?.top?.wayland ?? null
                                        live: false
                                    }
                                }
                            }
                            Rectangle {
                                anchors.fill: parent
                                radius: 12
                                color: root.held && root.over === desk.number ? Qt.alpha(Theme.primary, 0.25) : "transparent"
                                border.width: root.over === desk.number || desk.number === root.here ? 2 : 1
                                border.color: root.over === desk.number || desk.number === root.here ? Theme.primary : Qt.alpha(Theme.surfaceText, 0.22)
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.visit(desk.number)
                            }
                        }
                    }
                }

                Repeater {
                    model: root.cells
                    delegate: Item {
                        id: cell
                        required property var modelData
                        required property int index
                        readonly property bool out: root.spread || !modelData.here
                        readonly property bool lit: root.chosen === index
                        property real dx: 0
                        property real dy: 0
                        z: root.held === modelData ? 10 : 0
                        scale: root.held === modelData ? 0.55 : 1
                        Behavior on scale { NumberAnimation { duration: 120 } }
                        transform: Translate { x: cell.dx; y: cell.dy }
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
                            id: grip
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: root.held ? Qt.ClosedHandCursor : Qt.PointingHandCursor
                            property point start
                            property bool moved: false
                            function at(e) { return mapToItem(desks.parent, e.x, e.y); }
                            onPressed: e => {
                                start = at(e);
                                moved = false;
                            }
                            onPositionChanged: e => {
                                root.chosen = cell.index;
                                if (!pressed)
                                    return;
                                const p = at(e);
                                if (!moved && Math.hypot(p.x - start.x, p.y - start.y) < 12)
                                    return;
                                moved = true;
                                root.held = cell.modelData;
                                cell.dx = p.x - (cell.x + cell.width / 2);
                                cell.dy = p.y - (cell.y + cell.height / 2);
                                const d = desks.childAt(p.x - desks.x, p.y - desks.y);
                                root.over = d?.number ?? 0;
                            }
                            onReleased: {
                                if (moved && root.over > 0 && root.over !== cell.modelData.desk)
                                    root.send(cell.modelData, root.over);
                                root.held = null;
                                root.over = 0;
                                cell.dx = 0;
                                cell.dy = 0;
                            }
                            onCanceled: {
                                root.held = null;
                                root.over = 0;
                                cell.dx = 0;
                                cell.dy = 0;
                            }
                            onClicked: if (!moved) root.pick(cell.modelData)
                        }
                        Rectangle {
                            anchors { right: parent.right; top: parent.top; margins: 8 }
                            width: 28
                            height: 28
                            radius: 14
                            color: Theme.error
                            visible: cell.lit && root.spread && !root.held
                            StyledText {
                                anchors.centerIn: parent
                                text: "✕"
                                color: Theme.surface
                                font.pixelSize: 13
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.shut(cell.modelData)
                            }
                        }
                    }
                }
            }
        }
    }
}
