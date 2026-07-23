import QtQuick

import org.kde.kirigami as Kirigami

Kirigami.Dialog {
    default property Component sourceComponent
    property list<var> buttonEnablement
    padding: Kirigami.Units.largeSpacing
    standardButtons: Kirigami.Dialog.Apply | Kirigami.Dialog.Cancel
    onClosed: contentItem?.destroy()
    onOpened: buttonEnablement.forEach(([btn, fn]) => standardButton(btn).enabled = Qt.binding(fn))
    z: 0

    function show(properties) {
        contentItem = sourceComponent.createObject(this, properties)
        open()
    }
}