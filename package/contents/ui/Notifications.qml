import QtQuick

import org.kde.notification
import org.kde.plasma.core as PlasmaCore

import "components"

BaseObject {
    property bool enabled: Settings.notifications

    Component {
        id: notificationComponent
        Notification {
            componentName: "plasma_workspace"
            eventId: "notification"
            title: plasmoid.title
            iconName: plasmoid.icon
            autoDelete: true
        }
    }

    function createNotification(text) {
        enabled && notificationComponent.createObject(root, { text })?.sendEvent()
    }

    component ContextAction: PlasmaCore.Action {
        text: i18nc("@action:inmenu", "Enable Notifactions")
        icon.name: "notifications"
        checkable: true
        checked: Settings.notifications
        onToggled: Settings.notifications = checked
    }
}