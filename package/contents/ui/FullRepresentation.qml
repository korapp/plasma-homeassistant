import QtQuick
import QtQuick.Controls

import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.extras as PlasmaExtras
import org.kde.plasma.components as PlasmaComponents3

import org.kde.kirigami as Kirigami

import "components"

PlasmaExtras.Representation {
    Loader {
        id: gridLoader
        sourceComponent: gridComponent
        active: store.initialized && root.expanded
        anchors.fill: parent
    }

    Component {
        id: gridComponent
        ScrollView {
            GridView {
                interactive: false
                clip: true
                readonly property int dynamicColumnNumber: Math.min(Math.max(width / minItemWidth, 1), count)
                readonly property int dynamicCellWidth: Math.max(width / dynamicColumnNumber, minItemWidth)
                readonly property int minItemWidth: Kirigami.Units.iconSizes.enormous

                cellWidth: dynamicCellWidth
                cellHeight: minItemWidth / 2
                model: DisplayFilterModel {
                    sourceModel: store.itemModel
                    filterItems: DisplayFilterModel.Full
                }
                delegate: EntityWrapper {
                    width: GridView.view.cellWidth - Kirigami.Units.smallSpacing
                    height: GridView.view.cellHeight - Kirigami.Units.smallSpacing
                    entityColorAccent: plasmoid.configuration.entityColorAccent
                    flat: plasmoid.configuration.flat
                    showBackground: true
                    EntityDelegateTile {
                        anchors.fill: parent
                    }
                }
            }
        }
    }

    StatusIndicator {
        icon: "data-error"
        size: Kirigami.Units.iconSizes.small
        message: ha?.errorString || ''
        anchors {
            bottom: parent.bottom
            right: parent.right
        }
    }

    Loader {
        width: parent.width
        anchors.centerIn: parent
        active: ClientFactory.error
        sourceComponent: PlasmaExtras.PlaceholderMessage {
            text: i18nc("@info:status", "Failed to create WebSocket client")
            explanation: ClientFactory.errorString().replace(/file:.*:\d+:?\s/g, "")
            iconName: "error"
            helpfulAction: Action {
                icon.name: "link"
                text: i18nc("@action:button", "Show requirements")
                onTriggered: Qt.openUrlExternally(`${plasmoid.metaData.website}/tree/v${plasmoid.metaData.version}#requirements`)
            }
        }
    }

    Loader {
        anchors.centerIn: parent
        active: plasmoid.configurationRequired
            && (plasmoid.formFactor === PlasmaCore.Types.Vertical
            || plasmoid.formFactor === PlasmaCore.Types.Horizontal)
        sourceComponent: PlasmaComponents3.Button {
            icon.name: "configure"
            text: i18nd("plasmashellprivateplugin", "Configure…")
            onClicked: plasmoid.internalAction("configure").trigger()
        }
    }
}
