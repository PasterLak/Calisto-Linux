import QtQuick
import Quickshell
import qs.Common
import qs.Services
import "../calistoKit"

// Громкость: щелчок выключает звук, колесо меняет
Pill {
    glyph: AudioService.sinkVolumeIconName
    label: AudioService.sinkSilent ? "" : AudioService.sinkVolumePercent + "%"
    tint: AudioService.sinkSilent ? "muted" : "blue"
    pillClickAction: () => Quickshell.execDetached(["dms", "ipc", "call", "audio", "mute"])
    pillWheelAction: wheel => Quickshell.execDetached(["dms", "ipc", "call", "audio", wheel.angleDelta.y > 0 ? "increment" : "decrement", "5"])
}
