import QtQuick
import QtQuick.Controls

import org.kde.kirigami as Kirigami

Kirigami.Dialog {
    default property Component sourceComponent
    property list<var> buttonEnablement
    property Item dialogContent
    padding: Kirigami.Units.largeSpacing
    standardButtons: Kirigami.Dialog.Apply | Kirigami.Dialog.Cancel
    onClosed: dialogContent?.destroy()
    onOpened: buttonEnablement.forEach(([btn, fn]) => standardButton(btn).enabled = Qt.binding(fn))
    z: 0

    contentItem: ScrollView {
        Column {
            data: [dialogContent]
        }
    }

    function show(properties) {
        dialogContent = sourceComponent.createObject(this, properties)
        open()
    }
}