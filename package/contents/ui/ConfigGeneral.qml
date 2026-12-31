import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

import "components"

KCM.SimpleKCM {
    property string cfg_url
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
                onClicked: dh.show({ cfg_url })
            }
        }

        Item {
            Kirigami.FormData.isSection: true
            Kirigami.FormData.label: i18nc("@title:group", "Behavior")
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

    DialogHost {
        id: dh
        title: i18nc("@title", "Connections")
        onApplied: dialogContent.saveConfig().then(url => cfg_url = url).then(accept)
        buttonEnablement: [[Kirigami.Dialog.Apply, () => !!dialogContent?.acceptable]]
        ConfigConnections {}
    }

    actions: [
        Kirigami.Action {
            id: notifications
            fromQAction: plasmoid.contextualActions.find(a => a.objectName === "notifications")
            displayComponent: Switch {
                action: notifications
            }
        }
    ]
}