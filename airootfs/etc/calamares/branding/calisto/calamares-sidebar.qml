import io.calamares.ui 1.0
import io.calamares.core 1.0
import QtQuick
import QtQuick.Layouts

// Боковая панель установщика: шаги точками на линии, пройденные с галочкой
Rectangle {
    id: bar
    readonly property color accent: Branding.styleString(Branding.SidebarBackgroundCurrent)
    readonly property color ink: Branding.styleString(Branding.SidebarText)
    color: Branding.styleString(Branding.SidebarBackground)
    anchors.fill: parent

    Rectangle { anchors.right: parent.right; width: 1; height: parent.height; color: Qt.alpha(bar.ink, 0.08) }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 26
        spacing: 0

        Image {
            Layout.preferredWidth: 60; Layout.preferredHeight: 60
            source: "file:/" + Branding.imagePath(Branding.ProductLogo)
            sourceSize.width: 120; sourceSize.height: 120; smooth: true
        }
        Text { Layout.topMargin: 14; text: "Calisto"; color: bar.ink; font.family: "Adwaita Sans"; font.pixelSize: 25; font.weight: Font.Light }
        Text { Layout.bottomMargin: 30; text: "Installer"; color: Qt.alpha(bar.ink, 0.5); font.family: "Adwaita Sans"; font.pixelSize: 13 }

        Repeater {
            model: ViewManager
            Item {
                id: step
                readonly property bool now: index === ViewManager.currentStepIndex
                readonly property bool done: index < ViewManager.currentStepIndex
                Layout.fillWidth: true
                Layout.preferredHeight: 44
                MouseArea {
                    anchors.fill: parent; enabled: step.done && ViewManager.backEnabled; cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                    onClicked: { const to = index; for (let i = 0; i < 20 && ViewManager.currentStepIndex > to && ViewManager.backEnabled; i++) ViewManager.back() }
                }
                Rectangle { visible: index > 0; x: 11; y: 0; width: 2; height: 10; color: step.now || step.done ? Qt.alpha(bar.accent, 0.6) : Qt.alpha(bar.ink, 0.12) }
                Rectangle { visible: index < 7; x: 11; y: 34; width: 2; height: 10; color: step.done ? Qt.alpha(bar.accent, 0.6) : Qt.alpha(bar.ink, 0.12) }
                Rectangle {
                    width: 24; height: 24; radius: 12; anchors.verticalCenter: parent.verticalCenter
                    color: step.now ? bar.accent : step.done ? Qt.alpha(bar.accent, 0.22) : "transparent"
                    border.width: step.now ? 0 : 1; border.color: step.done ? Qt.alpha(bar.accent, 0.6) : Qt.alpha(bar.ink, 0.25)
                    Text { anchors.centerIn: parent; text: step.done ? "\u2713" : index + 1; color: step.now ? "#121218" : step.done ? bar.accent : Qt.alpha(bar.ink, 0.55); font.family: "Adwaita Sans"; font.pixelSize: 11; font.weight: Font.DemiBold }
                }
                Text { x: 38; anchors.verticalCenter: parent.verticalCenter; text: display; color: step.now ? bar.ink : Qt.alpha(bar.ink, step.done ? 0.7 : 0.45); font.family: "Adwaita Sans"; font.pixelSize: 14; font.weight: step.now ? Font.DemiBold : Font.Normal }
            }
        }
        Item { Layout.fillHeight: true }
    }
}
