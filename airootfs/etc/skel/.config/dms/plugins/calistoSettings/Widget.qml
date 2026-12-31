import QtQuick
import Quickshell
import qs.Common
import qs.Services
import "../calistoKit"

// Быстрый доступ к настройкам: левый щелчок Calisto Settings, правый все настройки оболочки
Pill {
    glyph: "settings"
    tint: "accent"
    pillClickAction: () => Quickshell.execDetached(["calisto-welcome"])
    pillRightClickAction: () => popoutService?.openSettings()
}
