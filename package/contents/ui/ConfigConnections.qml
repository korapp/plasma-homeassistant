import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import org.kde.kirigami as Kirigami

Kirigami.Dialog {
    title: i18nc("@title", "Connections")
    padding: Kirigami.Units.largeSpacing
    property bool busy
    readonly property bool acceptable: url.acceptableInput && token.acceptableInput
    signal connectionAccepted(string url)

    standardButtons: DialogButtonBox.Apply | DialogButtonBox.Cancel
    onApplied: save()
    Component.onCompleted: standardButton(Kirigami.Dialog.Apply).enabled = Qt.binding(() => acceptable)

    Kirigami.FormLayout {
        Kirigami.InlineMessage {
            id: inlineError
            type: Kirigami.MessageType.Error
            Layout.fillWidth: true

            function show(text) {
                Object.assign(inlineError, { text, visible: true })
            }
        }

        Secrets {
            id: secrets
            property string token
            onReady: {
                restore(cfg_url)
                list().then(urls => (url.model = urls))
            }

            function restore(entryKey) {
                if (!entryKey) {
                    return this.token = ""
                }
                get(entryKey)
                    .then(t => this.token = t)
                    .catch(() => this.token = "")
            }
        }

        ComboBox {
            id: url
            editable: true
            onModelChanged: currentIndex = indexOfValue(cfg_url)
            onActiveFocusChanged: !activeFocus && accepted()
            onActivated: (editText = currentValue) && accepted()
            onAccepted: secrets.restore(editText)
            validator: RegularExpressionValidator {
                regularExpression: /^https?:\/\/\w+[\w.-]+\w+(?::\d{2,5})?$/
            }
            Kirigami.FormData.label: i18n("Home Assistant URL")
            Layout.fillWidth: true
        }

        Label {
            text: i18n("Make sure the URL includes the protocol and port. For example:\nhttp://homeassistant.local:8123\nhttps://example.duckdns.org")
        }

        TextField {
            id: token
            text: secrets.token
            validator: RegularExpressionValidator {
                regularExpression: /^[\w-]+\.[\w-]+\.[\w-]+$/
            }
            Kirigami.FormData.label: i18n("Token")
        }

        Label {
            text: i18n("Get token from your profile page")
        }

        Kirigami.UrlButton {
            url: url.editText + "/profile/security"
            visible: url.editText
        }
    }

    BusyIndicator {
        anchors.centerIn: parent
        visible: busy
    }

    function saveConfig() {
        busy = true
        return ClientFactory.test(url.editText, token.text)
            .then(v => secrets.set(...v))
            .then(() => close() || connectionAccepted(url.editText))
            .catch(inlineError.show)
            .finally(() => busy = false)
    }
}