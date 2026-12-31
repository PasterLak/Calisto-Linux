import QtQuick
import Quickshell
import qs.Common
import qs.Services
import "../calistoKit"

// Обновления: число рядом, если они есть
Pill {
    glyph: SystemUpdateService.updateCount > 0 ? "system_update_alt" : "check_circle"
    label: SystemUpdateService.updateCount > 0 ? SystemUpdateService.updateCount : ""
    tint: SystemUpdateService.updateCount > 0 ? "peach" : "green"
    pillClickAction: () => Quickshell.execDetached(["calisto-update", "--window"])
}
