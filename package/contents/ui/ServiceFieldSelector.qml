import QtQuick
import QtQuick.Controls
import QtQuick.Dialogs

import org.kde.kirigami as Kirigami

import "../code/color.js" as Color
import "components"

Loader {
    id: loader
    property var attributes
    property var def
    property string type
    property string placeholder
    property var value
    readonly property var reg: ({
        color_rgb,
        color_temp,
        number,
        object: text,
        select: combo,
        slider,
        state: combo,
        text
    })

    signal selected(value: var)

    sourceComponent: type ? reg[def.mode || type] || text : separator

    Component {
        id: number
        SpinBox {
            from: def.min
            to: def.max
            stepSize: def.step || 1
            value: loader.value || 0
            onValueModified: selected(value)
        }
    }

    Component {
        id: color_rgb
        Button {
            text: dialog.selectedColor.toString()
            Kirigami.Theme.inherit: false
            Kirigami.Theme.backgroundColor: dialog.selectedColor
            onClicked: dialog.open()
            ColorDialog {
                id: dialog
                selectedColor: Color.rgb.fromHa(loader.value)
                onAccepted: selected(Color.rgb.toHa(selectedColor))
            }
        }
    }

    Component {
        id: combo
        RestorableComboBox {
            function getAttribute(ref) {
                return ref + (ref.endsWith('_mode') ? 's' : '_list')
            }
            function getModel() {
                if (type === 'state') return attributes[getAttribute(def.attribute)]
                if (type === 'select') return def.options
            }
            model: getModel()
            initialValue: loader.value
            onActivated: selected(currentValue)
        }
    }

    Component {
        id: slider
        Slider {
            from: def.min
            to: def.max
            stepSize: def.step || 1
            value: loader.value || 0
            onValueChanged: selected(value)
            ToolTip.text: value
        }
    }

    Component {
        id: color_temp
        Slider {
            from: def.min
            to: def.max
            value: loader.value || 0
            stepSize: 100
            onMoved: selected(value)
            Kirigami.Theme.inherit: false
            Kirigami.Theme.highlightColor: Color.kelvinToColor(value)
            Kirigami.Theme.backgroundColor: Color.kelvinToColor(value)
            ToolTip.text: value
        }
    }

    Component {
        id: text
        TextField {
            text: loader.value || ''
            placeholderText: loader.placeholder || ''
        }
    }

    Component {
        id: separator
        Kirigami.Separator {}
    }
}