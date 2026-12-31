import QtQuick
import Quickshell
import qs.Common
import qs.Services
import "../calistoKit"

// Сеть и звук, щелчок открывает быстрые настройки, колесо меняет громкость
Pill {
    id: root
    glyph: NetworkService.networkStatus === "ethernet" || NetworkService.ethernetConnected ? "lan" : NetworkService.wifiSignalIcon
    tint: NetworkService.networkStatus === "disconnected" ? "muted" : "teal"
    pillClickAction: (x, y, width, section, screen) => openPopout("controlCenterLoader", "toggleControlCenter", [x, y, width, section, screen])
    pillWheelAction: wheel => Quickshell.execDetached(["dms", "ipc", "call", "audio", wheel.angleDelta.y > 0 ? "increment" : "decrement", "5"])
}
