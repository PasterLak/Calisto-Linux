import QtQuick
import Qt.labs.folderlistmodel
import Quickshell
import qs.Common
import qs.Services
import qs.Widgets
import "../calistoKit"

// Корзина: левый щелчок открывает, правый очищает (с вопросом), файлы можно бросать мышкой
Pill {
    id: root

    FolderListModel {
        id: files
        folder: "file://" + encodeURI(TrashService.trashFilesDir)
        showDirs: true
        showHidden: true
        showDotAndDotDot: false
        nameFilters: ["*"]
        onCountChanged: {
            if (count > 0)
                root.full = true;
            else if (root.full)
                emptied.restart();
        }
    }
    property bool full: false

    Timer {
        id: emptied
        interval: 600
        onTriggered: {
            if (files.count > 0)
                return;
            root.full = false;
            Quickshell.execDetached(["sh", "-c", `hyprctl clients -j | jq -r '.[] | select(.class == "org.gnome.Nautilus" and (.title | IN("Trash", "Papierkorb", "Корзина"))) | .address' | while read -r a; do hyprctl dispatch "hl.dsp.send_shortcut({ mods = \\"CTRL\\", key = \\"w\\", window = \\"address:$a\\" })"; done`]);
        }
    }

    pillClickAction: () => Quickshell.execDetached(["nautilus", "--new-window", "trash:///"])
    pillRightClickAction: () => {
        if (files.count > 0)
            TrashService.emptyTrashConfirmRequested(files.count);
    }
    pillDropAction: drop => {
        for (const u of drop.urls ?? [])
            Quickshell.execDetached(["gio", "trash", u.toString()]);
        drop.accept();
    }
    glyph: files.count > 0 ? "auto_delete" : "delete"
    tint: files.count > 0 ? "peach" : "muted"
}
