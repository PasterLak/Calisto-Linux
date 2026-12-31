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
