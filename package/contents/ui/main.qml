import QtQuick

import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore

import "."

PlasmoidItem {
    id: root
    compactRepresentation: CompactRepresentation {}
    fullRepresentation: FullRepresentation {}
    Plasmoid.backgroundHints: PlasmaCore.Types.StandardBackground | PlasmaCore.Types.ConfigurableBackground
    Plasmoid.configurationRequired: !ClientFactory.error && !(url && ha?.token && store.items.length)
    Plasmoid.busy: !ClientFactory.error && !plasmoid.configurationRequired && !store.initialized
    toolTipMainText: ""
    toolTipSubText: ""

    readonly property string url: plasmoid.configuration.url
    property QtObject ha

    onUrlChanged: url && initClient(url)

    Plasmoid.contextualActions: [
        PlasmaCore.Action {
            text: i18nc("@action:inmenu", "Open %1", url)
            icon.name: "open-link-symbolic"
            onTriggered: Qt.openUrlExternally(url)
        },
        Notifications.ContextAction {
            objectName: "notifications"
        }
    ]

    Store {
        id: store
        items: JSON.parse(plasmoid.configuration.items)
        language: Qt.locale().name.substring(0,2)
    }

    Notifications {
        id: notifications
    }

    function initClient(url) {
        ha = ClientFactory.getClient(root, url)
        store.setClient(ha)
    }

    Experiments {}
}