import QtQuick
import QtQuick.Controls

import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

import "components"

KCM.SimpleKCM {
    property string cfg_url
    property alias cfg_notificationsEnabled: notificationsEnabled.checked
    property alias cfg_scrollStep: scrollStepSlider.value

    Kirigami.FormLayout {
        Layout.preferredWidth: 600
        Item {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: i18nc("@title:group", "Connection")
        }

        Row {
            Kirigami.FormData.label: i18n("Home Assistant URL")

            Button {
                text: cfg_url || i18nd("plasmashellprivateplugin", "Configure…")
                onClicked: connectionComponent.createObject(this)
            }
        }

        Item {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: i18nc("@title:group", "Behavior")
        }

        CheckBox {
            id: notificationsEnabled
            Kirigami.FormData.label: i18nc("@label", "Enable notifications")
        }

        SliderBox {
            id: scrollStepSlider
            from: 0.01
            to: 0.15
            stepSize: 0.01
            textFromValue: v => i18ncp("@label", "%1 %pt", "%1 %pts", v)
            Kirigami.FormData.label: i18nc("@label", "Scroll step")
            Layout.fillWidth: true
            Layout.minimumWidth: 300
        }
    }

    Component {
        id: connectionComponent
        ConfigConnections {
            visible: true
            onConnectionAccepted: url => cfg_url = url
            onClosed: destroy()
        }
    }
}