import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import org.kde.kirigami as Kirigami

import "components"

Kirigami.FormLayout {
    id: serviceForm
    required property var action
    property alias targetEnabled: targetSelector.enabled
    readonly property alias domain: domainSelector.text
    readonly property alias service: serviceSelector.service
    readonly property var target: entities[targetSelector.text]

    function assignActionData(data) {
        action.data = Object.assign({}, action.data, data)
    }

    function clearActionDataProperty(key) {
        delete action.data?.[key]
    }

    TextField {
        Kirigami.FormData.label: i18nc("@label:textbox", "Domain")
        id: domainSelector
        text: action.domain
        onEditingFinished: {
            if (action.domain === text) return
            action.domain = text
            targetSelector.text = ""
        }
        Autocompletion {
            model: services.getDomains()
        }
    }

    ServiceSelector {
        Kirigami.FormData.label: i18nc("@label", "Service")
        id: serviceSelector
        domain: serviceForm.domain
        initialValue: action.service
        onServiceChanged: action.service = service
    }

    TextField {
        id: targetSelector
        Kirigami.FormData.label: i18nc("@label:textbox", "Target")
        text: action.target?.entity_id
        onEditingFinished: action.target = { entity_id: text }
        Autocompletion {
            model: Object.keys(entities).filter(k => k.startsWith(domain)).sort()
        }
    }

    Repeater {
        readonly property bool allSet: !!(domain && service && target)
        model: allSet && services.getService(domain, service)
            .filterFields(f => f.isApplicableTo(target) && f.hasSelector())
        delegate: CheckableFormControl {
            Kirigami.FormData.label: field.name.replace(/_/g, " ")
            readonly property var field: modelData || {}
            readonly property var selector: field.selector || {}
            readonly property string selectorType: Object.keys(selector)[0] || ''
            readonly property var selectorDef: selector[selectorType] || {}
            readonly property var storedValue: action.data?.[field.name]
            checked: !!storedValue

            ServiceFieldSelector {
                def: selectorDef
                type: selectorType
                placeholder: field.example || null
                attributes: target.attributes
                value: storedValue
                onSelected: value => assignActionData({ [field.name]: value })
                onEnabledChanged: !enabled && clearActionDataProperty(field.name)
                Layout.fillWidth: true
            }

            Label {
                visible: !!text
                text: selectorDef.unit_of_measurement || ''
            }
        }
    }

    component ServiceSelector: RestorableComboBox {
        required property string domain
        readonly property list<string> serviceNames: services.getNames(domain)
        property var service: currentValue
        property var serviceFilter
        visible: !!count
        model: serviceFilter ? serviceNames.filter(serviceFilter) : serviceNames
    }
}