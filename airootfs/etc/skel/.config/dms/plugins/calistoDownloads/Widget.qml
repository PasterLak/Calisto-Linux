import QtQuick
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Io
import qs.Common
import qs.Widgets
import qs.Modules.Plugins
import "../calistoKit"

// Загрузки: левый щелчок показывает последние файлы, правый открывает папку
Pill {
    id: root
    layerNamespacePlugin: "calisto-downloads"

    readonly property string lang: Qt.locale().name.substring(0, 2)
    readonly property var words: ({
            "de": ["Downloads", "Ordner öffnen", "Noch keine Downloads"],
            "ru": ["Загрузки", "Открыть папку", "Загрузок пока нет"]
        })[lang] ?? ["Downloads", "Open folder", "No downloads yet"]
    property string dir: Quickshell.env("HOME") + "/Downloads"

    function icon(name) {
        const e = name.split(".").pop().toLowerCase();
        const kinds = {
            "image": ["png", "jpg", "jpeg", "gif", "webp", "svg", "avif"],
            "movie": ["mp4", "mkv", "webm", "avi", "mov"],
            "music_note": ["mp3", "flac", "ogg", "wav", "m4a", "opus"],
            "folder_zip": ["zip", "7z", "rar", "gz", "xz", "zst", "tar", "tgz"],
            "picture_as_pdf": ["pdf"],
            "album": ["iso", "img"],
            "deployed_code": ["deb", "rpm", "appimage", "flatpakref", "exe"]
        };
        return Object.keys(kinds).find(k => kinds[k].includes(e)) ?? "draft";
    }

    function open(path) {
        Quickshell.execDetached(["xdg-open", path]);
    }

    // Папка зависит от языка системы
    Process {
        running: true
        command: ["xdg-user-dir", "DOWNLOAD"]
        stdout: StdioCollector {
            onStreamFinished: if (text.trim())
                root.dir = text.trim()
        }
    }

    FolderListModel {
        id: files
        folder: "file://" + encodeURI(root.dir)
        showDirs: true
        showDotAndDotDot: false
        sortField: FolderListModel.Time
        nameFilters: ["*"]
    }

    property var recent: []
    function refresh() {
        const list = [];
        for (let i = 0; i < Math.min(8, files.count); i++)
            list.push({ "fileName": files.get(i, "fileName"), "filePath": files.get(i, "filePath"), "fileIsDir": files.get(i, "fileIsDir") });
        recent = list;
    }
    Connections {
        target: files
        function onModelReset() { root.refresh(); }
        function onRowsInserted() { root.refresh(); }
        function onRowsRemoved() { root.refresh(); }
        function onDataChanged() { root.refresh(); }
        function onLayoutChanged() { root.refresh(); }
        function onStatusChanged() { root.refresh(); }
    }

    pillRightClickAction: () => root.open(root.dir)
    glyph: "download"
    tint: "blue"

    popoutWidth: 380
    popoutContent: Component {
        PopoutComponent {
            id: pop
            headerText: root.words[0]

            StyledText {
                visible: files.count === 0
                width: parent.width
                height: 64
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                text: root.words[2]
                color: Theme.surfaceVariantText
                font.pixelSize: Theme.fontSizeMedium
            }

            Repeater {
                model: root.recent
                delegate: Rectangle {
                    id: row
                    required property var modelData
                    width: parent?.width ?? 0
                    height: 42
                    radius: 12
                    color: area.containsMouse ? Qt.alpha(Theme.surfaceText, 0.09) : "transparent"
                    DankIcon {
                        id: kind
                        anchors { left: parent.left; leftMargin: 12; verticalCenter: parent.verticalCenter }
                        name: row.modelData.fileIsDir ? "folder" : root.icon(row.modelData.fileName)
                        size: 22
                        color: Theme.primary
                    }
                    StyledText {
                        anchors { left: kind.right; leftMargin: 12; right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter }
                        text: row.modelData.fileName
                        elide: Text.ElideMiddle
                        color: Theme.surfaceText
                        font.pixelSize: Theme.fontSizeMedium
                    }
                    MouseArea {
                        id: area
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            root.open(row.modelData.filePath);
                            pop.closePopout?.();
                        }
                    }
                }
            }

            Item { width: 1; height: 8 }

            Rectangle {
                width: parent.width
                height: 40
                radius: 12
                color: Qt.alpha(Theme.primary, all.containsMouse ? 0.32 : 0.2)
                StyledText {
                    anchors.centerIn: parent
                    text: root.words[1]
                    color: Theme.surfaceText
                    font.pixelSize: Theme.fontSizeMedium
                }
                MouseArea {
                    id: all
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        root.open(root.dir);
                        pop.closePopout?.();
                    }
                }
            }
        }
    }
}
