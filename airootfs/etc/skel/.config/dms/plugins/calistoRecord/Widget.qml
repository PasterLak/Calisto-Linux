import QtQuick
import Quickshell
import Quickshell.Io
import "../calistoKit"

// Видна, только пока calisto-record пишет экран: сколько идёт запись, клик останавливает
Pill {
    id: root
    property real since: 0
    property real now: 0
    glyph: "stop_circle"
    filled: true
    tint: "red"
    label: Math.floor(now / 60) + ":" + String(now % 60).padStart(2, "0")
    pillClickAction: () => Quickshell.execDetached(["calisto-record"])
    onSinceChanged: setVisibilityOverride(since > 0)
    Component.onCompleted: setVisibilityOverride(false)

    Timer {
        interval: 1000
        repeat: true
        triggeredOnStart: true
        running: root.since > 0
        onTriggered: root.now = Math.max(0, Math.floor(Date.now() / 1000 - root.since))
    }
    // Сам файл появляется и исчезает, поэтому раз в 2 секунды проверяем; пустая проверка ничего не стоит
    Timer {
        interval: 2000
        repeat: true
        running: true
        onTriggered: state.reload()
    }
    FileView {
        id: state
        path: Quickshell.env("XDG_RUNTIME_DIR") + "/calisto-record"
        printErrors: false
        onLoaded: root.since = parseInt(text()) || 0
        onLoadFailed: root.since = 0
    }
}
