import QtQuick
Rectangle {
    color: "#1a1a22"
    property var lines: ["Super + F1: all shortcuts", "Super + D: apps", "Super + T: tiling or floating windows", "Every update creates a snapshot first"]
    property int i: 0
    function onActivate() {}
    function onLeave() {}
    Timer { interval: 6000; running: true; repeat: true; onTriggered: parent.i = (parent.i + 1) % parent.lines.length }
    Image { source: "welcome.png"; anchors.fill: parent; fillMode: Image.PreserveAspectCrop; opacity: 0.85 }
    Text { anchors.centerIn: parent; text: parent.lines[parent.i]; color: "#e4e4ee"; font.pixelSize: 28; font.weight: Font.Light; font.family: "Adwaita Sans" }
}
