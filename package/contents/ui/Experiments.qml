pragma Singleton

import QtQuick
import QtQuick.Controls

import org.kde.kirigami as Kirigami

QtObject {
    property bool enabled
    property var _plasmoids: new Set()
    readonly property list<string> configs: ["entityColorAccent"]

    function register(plasmoid) {
        _plasmoids.add(plasmoid)
        enabled = plasmoid.configuration.experiments
        plasmoid.onUserConfiguringChanged.connect(() => enabled = plasmoid.configuration.experiments)
    }

    function resetExperimentalConfigs({ configuration } = {}) {
        configs.forEach(c => configuration[c] = configuration[c + "Default"])
    }

    onEnabledChanged: {
        _plasmoids.forEach(p => p.configuration.experiments = enabled)
        if (!enabled) _plasmoids.forEach(resetExperimentalConfigs)
    }

    component Config: Item {
        property string prefix: "🧪"
        Component.onCompleted: {
            parent.visible = Qt.binding(() => plasmoid.configuration.experiments)
            parent.Kirigami.FormData.label = prefix + parent.Kirigami.FormData.label
        }
    }

    component ToggleAction: Kirigami.Action {
        text: i18nc("@action:inmenu", "Experiments")
        checked: plasmoid.configuration.experiments
        visible: Experiments.configs.length
        onToggled: plasmoid.configuration.experiments = checked
        ToolTip.text: i18nc("@info:tooltip", "Enables features that are still being evaluated. They may change or be discontinued at any time.")
    }
}