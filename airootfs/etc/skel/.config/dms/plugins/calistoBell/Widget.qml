import QtQuick
import Quickshell
import qs.Common
import qs.Services
import "../calistoKit"

// Уведомления, правый щелчок включает «Не беспокоить»
Pill {
    glyph: SessionData.doNotDisturb ? "notifications_off" : "notifications"
    badge: !SessionData.doNotDisturb && NotificationService.notifications.length > 0
    tint: SessionData.doNotDisturb ? "muted" : "pink"
    pillClickAction: (x, y, width, section, screen) => openPopout("notificationCenterLoader", "toggleNotificationCenter", [x, y, width, section, screen])
    pillRightClickAction: () => SessionData.setDoNotDisturb(!SessionData.doNotDisturb)
    Binding {
        target: PopoutService.notificationCenterPopout; property: "popupWidth"; value: 340
        when: PopoutService.notificationCenterPopout !== null
    }
}
