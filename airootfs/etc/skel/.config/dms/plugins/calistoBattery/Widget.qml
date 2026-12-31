import QtQuick
import Quickshell
import qs.Common
import qs.Services
import "../calistoKit"

// Заряд и режимы питания. Без батареи: вилка, режимы открываются так же
Pill {
    glyph: BatteryService.getBatteryIcon()
    label: BatteryService.batteryAvailable ? Math.round(BatteryService.batteryLevel) + "%" : ""
    tint: BatteryService.isCriticalBattery ? "red" : BatteryService.isLowBattery ? "peach" : "green"
    pillClickAction: (x, y, width, section, screen) => openPopout("batteryPopoutLoader", "toggleBattery", [x, y, width, section, screen])
    Binding {
        target: PopoutService.batteryPopout; property: "popupWidth"; value: 350
        when: PopoutService.batteryPopout !== null
    }
}
