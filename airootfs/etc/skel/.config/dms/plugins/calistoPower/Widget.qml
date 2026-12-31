import QtQuick
import Quickshell
import qs.Common
import qs.Services
import "../calistoKit"

// Выключение. Красная всегда, какие бы цвета значков ни были выбраны
Pill {
    glyph: "power_settings_new"
    tint: "red"
    pillClickAction: () => popoutService?.togglePowerMenu()
}
