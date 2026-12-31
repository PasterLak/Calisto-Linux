import QtQuick
import Quickshell
import qs.Common
import qs.Services
import "../calistoKit"

// Быстрый доступ к настройкам: левый щелчок Calisto Settings, правый все настройки оболочки
Pill {
    glyph: "settings"
    tint: "accent"
    pillClickAction: () => Quickshell.execDetached(["calisto-settings"])
    pillRightClickAction: () => popoutService?.openSettings()

    function startAtAvatars() {
        const all = Object.assign({}, CacheData.fileBrowserSettings);
        all.profile = Object.assign({}, all.profile, { "lastPath": "/usr/share/calisto/avatars" });
        CacheData.fileBrowserSettings = all;
    }

    Connections {
        target: popoutService?.settingsModal ?? null
        function onVisibleChanged() {
            startAtAvatars();
        }
    }

    Timer {
        interval: 15000
        running: true
        onTriggered: {
            if (popoutService?.settingsModalLoader)
                popoutService.settingsModalLoader.activeAsync = true;
        }
    }
}
