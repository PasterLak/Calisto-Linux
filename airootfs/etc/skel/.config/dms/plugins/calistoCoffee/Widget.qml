import QtQuick
import Quickshell
import qs.Common
import qs.Services
import "../calistoKit"

// Кофеин: пока чашка закрашена, компьютер не засыпает
Pill {
    glyph: "coffee"
    filled: SessionService.idleInhibited
    tint: "peach"
    pillClickAction: () => SessionService.toggleIdleInhibit()
}
