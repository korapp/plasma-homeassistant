import QtQuick
import QtQuick.Controls

import org.kde.kirigami as Kirigami

import "components"
import "../code/model.mjs" as Model
import "../code/formatter.mjs" as Formatter
import "../code/attributesBlacklist.mjs" as Ab

Kirigami.FormLayout {
    required property var item
    readonly property bool advancedMode: plasmoid.configuration.itemAdvancedMode
    readonly property var entity: item.entity_id && entities[item.entity_id] || {}

    TextField {
        Kirigami.FormData.label: i18nc("@label:textbox", "Entity")
        text: item.entity_id
        onEditingFinished: {
            item.entity_id = text
            itemChanged()
        }
        Autocompletion {
            model: Object.keys(entities).sort()
        }
    }

    RestorableComboBox {
        readonly property int steps: 7
        Kirigami.FormData.label: i18nc("@label:listbox number format", "Precision")
        visible: !isNaN(+entity.state) && !attributeSelector.enabled
        model: [{
            text: i18nc("@item:inlistbox number format", "%1 (raw)", entity.state),
            value: undefined
        }, ...Array.from({ length: steps }, (_, i) => ({
            text: Formatter.formatIfNumber(entity.state, i),
            value: i
        }))]
        textRole: "text"
        valueRole: "value"
        onActivated: item.value_number_precision = currentValue
        initialValue: item.value_number_precision
        Component.onCompleted: parent.onEntityChanged.connect(() => visible && selectByValue(Formatter.getDefaultPrecision(entity.state)))
    }

    CheckableFormControl {
        Kirigami.FormData.label: i18nc("@label", "Display attribute")
        visible: attributeSelector.model?.length > 0
        checked: ~attributeSelector.currentIndex
        RestorableComboBox {
            id: attributeSelector
            model: entity.attributes ? Ab.filter(Object.keys(entity.attributes)).sort() : []
            onActivated: index => item.attribute = model[index]
            initialValue: item.attribute
            onEnabledChanged: !enabled && activated(-1)
        }
    }

    TextField {
        text: item.name || ''
        placeholderText: entity.attributes?.friendly_name || ''
        onTextChanged: item.name = text
        Kirigami.FormData.label: i18nc("@label:textbox", "Name")
    }

    TextField {
        Kirigami.FormData.label: i18nc("@label:textbox", "Icon")
        readonly property string sourceIcon: entity.attributes?.icon || defaultIcons?.get(entity, item) || ''
        text: item.icon || ''
        placeholderText: sourceIcon || i18nc('@info:placeholder', 'mdi: | plasma: | path | http://')
        onTextChanged: item.icon = text
        DynamicIcon {
            name: parent.text || parent.sourceIcon
            anchors.right: parent.right;
            height: parent.height
            width: height
        }
    }

    CheckBox {
        Kirigami.FormData.label: i18nc("@label", "Hide when no state")
        checked: item.display & DisplayFilterModel.WithValue
        onToggled: item.display = item.display ^ DisplayFilterModel.WithValue
    }

    CheckBox {
        Kirigami.FormData.label: i18nc("@label", "Notify about changes")
        checked: !!item.notify
        onCheckedChanged: item.notify = checked
    }

    SimpleServiceSelector {
        Kirigami.FormData.label: i18nc("@label", "Click action")
        actionId: "default_action"
    }

    SimpleServiceSelector {
        Kirigami.FormData.label: i18nc("@label", "Double click action")
        actionId: "dclick_action"
    }

    SimpleServiceSelector {
        id: sas
        Kirigami.FormData.label: i18nc("@label", "Scroll action")
        actionId: "scroll_action"
        serviceFilter: k => getNumberFields(k).length

        RestorableComboBox {
            model: getNumberFields(sas.action?.service).map(e => e.name)
            onCurrentValueChanged: sas.assignAction({ data_field: currentValue })
            initialValue: sas.action?.data_field
            fallbackIndex: 0
        }
    }

    DialogHost {
        id: serviceDialog
        standardButtons: Kirigami.Dialog.Ok | Kirigami.Dialog.Cancel
        onAccepted: acceptedCallback?.(dialogContent)
        property var acceptedCallback
        ConfigItemActionForm {}

        function withProps(props) {
            return Object.assign(this, props)
        }
    }

    component SimpleServiceSelector: CheckableFormControl {
        id: sss
        required property string actionId
        property var action: item[actionId] || new Model.EntityAction(item, item[actionId])
        property var serviceFilter
        checked: !!action.service
        visible: !!loader.item?.count || advancedMode
        onCheckedChanged: if (!checked) assignAction({ service: undefined })

        Loader {
            id: loader
            sourceComponent: advancedMode ? button : selector
        }

        Component {
            id: selector
            ConfigItemActionForm.ServiceSelector {
                domain: sss.action.domain || ""
                initialValue: sss.action.service
                serviceFilter: sss.serviceFilter
                onServiceChanged: sss.assignAction({ service })
            }
        }

        Component {
            id: button
            Button {
                text: sss.action.service || i18nc("@label", "Action…")
                icon.name: "view-form"
                onClicked: serviceDialog.withProps({
                    acceptedCallback: d => sss.assignAction(d.action),
                    title: sss.Kirigami.FormData.label
                }).show({ action: sss.action, targetEnabled: actionId !== "scroll_action" })
            }
        }

        function assignAction(part) {
            item[actionId] = Object.assign(action, part)
            Qt.callLater(actionChanged)
        }
    }

    function getNumberFields(serviceName) {
        if (!serviceName) return []
        return services.getService(item.domain, serviceName)
            .filterFields(f => f.isNumber() && f.isApplicableTo(entity) && f.hasCorrespondingAttribute(entity), true)
    }
}