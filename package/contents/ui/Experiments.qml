import QtQuick

import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore

QtObject {
    readonly property list<string> configs: ["entityColorAccent"]

    Component.onCompleted: plasmoid.setInternalAction("experiments", coreToggleAction)

    function resetExperimentalConfigs({ configuration } = {}) {
        configs.forEach(c => configuration[c] = configuration[c + "Default"])
    }

    property PlasmaCore.Action coreToggleAction: PlasmaCore.Action {
        icon.name: "applications-science-symbolic"
        text: i18nc("@action:inmenu", "Experiments")
        toolTip: i18nc("@info:tooltip", "Enables features that are still being evaluated. They may change or be discontinued at any time.")
        checkable: true
        visible: configs.length
        checked: Settings.experiments
        onToggled: {
            Settings.experiments = checked
            if(!checked) resetExperimentalConfigs(plasmoid)
        }
    }

    component Config: Item {
        property string prefix: "🧪"
        Component.onCompleted: {
            parent.visible = Qt.binding(() => plasmoid.internalAction("experiments").checked)
            parent.Kirigami.FormData.label = prefix + parent.Kirigami.FormData.label
        }
    }

    component ToggleAction: Kirigami.Action {
        fromQAction: plasmoid.internalAction("experiments")
    }
}