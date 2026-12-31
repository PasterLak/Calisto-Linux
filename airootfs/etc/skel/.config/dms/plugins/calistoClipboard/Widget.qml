import QtQuick
import Quickshell
import qs.Common
import qs.Services
import "../calistoKit"

Pill {
    glyph: "content_paste"
    tint: "yellow"
    pillClickAction: () => Quickshell.execDetached(["dms", "ipc", "call", "clipboard", "toggle"])
}
