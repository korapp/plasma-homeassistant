import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

RowLayout {
    property alias checked: checkBox.checked
    default property alias contentData: content.data

    CheckBox {
        id: checkBox
        Layout.alignment: Qt.AlignVCenter
    }

    RowLayout {
        id: content
        enabled: checkBox.checked
    }
}