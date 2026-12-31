import QtQuick
import Quickshell
import Quickshell.Io
import qs.Common
import qs.Widgets
import qs.Modules.Plugins
import "../calistoKit"

Pill {
    id: root
    layerNamespacePlugin: "calisto-drives"
    property var drives: []
    readonly property string title: ({ "de": "Laufwerke", "ru": "Диски" })[Qt.locale().name.substring(0, 2)] ?? "Drives"

    function run(what, id) {
        Quickshell.execDetached(["calisto-drives", what, id]);
    }

    glyph: "usb"
    tint: "accent"
    onDrivesChanged: setVisibilityOverride(drives.length > 0)
    Component.onCompleted: setVisibilityOverride(false)
    pillRightClickAction: () => {
        if (drives.length > 0)
            run("open", drives[0].id);
    }

    FileView {
        path: Quickshell.env("XDG_RUNTIME_DIR") + "/calisto-drives.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            try {
                root.drives = JSON.parse(text());
            } catch (e) {}
        }
    }

    popoutWidth: 340
    popoutContent: Component {
        PopoutComponent {
            id: pop
            headerText: root.title

            Repeater {
                model: root.drives
                delegate: Rectangle {
                    id: row
                    required property var modelData
                    width: parent?.width ?? 0
                    height: 52
                    radius: 12
                    color: area.containsMouse ? Qt.alpha(Theme.surfaceText, 0.09) : "transparent"
                    DankIcon {
                        id: kind
                        anchors { left: parent.left; leftMargin: 12; verticalCenter: parent.verticalCenter }
                        name: row.modelData.removable ? "usb" : "hard_drive"
                        size: 22
                        color: Theme.primary
                    }
                    Column {
                        anchors { left: kind.right; leftMargin: 12; right: eject.left; rightMargin: 8; verticalCenter: parent.verticalCenter }
                        StyledText {
                            width: parent.width
                            text: row.modelData.name
                            elide: Text.ElideRight
                            color: Theme.surfaceText
                            font.pixelSize: Theme.fontSizeMedium
                        }
                        StyledText {
                            visible: text !== ""
                            text: row.modelData.size
                            color: Theme.surfaceVariantText
                            font.pixelSize: Theme.fontSizeSmall
                        }
                    }
                    MouseArea {
                        id: area
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            root.run("open", row.modelData.id);
                            pop.closePopout?.();
                        }
                    }
                    Rectangle {
                        id: eject
                        visible: row.modelData.mounted
                        width: 36
                        height: 36
                        radius: 18
                        anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
                        color: Qt.alpha(Theme.surfaceText, out.containsMouse ? 0.16 : 0.06)
                        DankIcon {
                            anchors.centerIn: parent
                            name: "eject"
                            size: 20
                            color: Theme.surfaceText
                        }
                        MouseArea {
                            id: out
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                root.run("eject", row.modelData.id);
                                pop.closePopout?.();
                            }
                        }
                    }
                }
            }
            Item { width: 1; height: 8 }
        }
    }
}
