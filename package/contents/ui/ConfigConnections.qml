import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import org.kde.kirigami as Kirigami

Kirigami.FormLayout {
    property string cfg_url
    property bool busy
    readonly property bool acceptable: url.acceptableInput && token.acceptableInput

    Secrets {
        id: secrets
        property string token
        onReady: {
            restore(cfg_url)
            list().then(urls => (url.model = urls))
        }

        function restore(entryKey) {
            if (!entryKey) return this.token = ""
            get(entryKey)
                .then(t => this.token = t)
                .catch(() => this.token = "")
        }
    }

    Kirigami.InlineMessage {
        id: inlineError
        type: Kirigami.MessageType.Error
        visible: !!text
        anchors.left: parent.left
        anchors.right: parent.right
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

    BusyIndicator {
        anchors.centerIn: parent
        visible: busy
    }

    function saveConfig() {
        busy = true
        return ClientFactory.test(url.editText, token.text)
            .then(v => secrets.set(...v))
            .then(() => cfg_url = url.editText)
            .catch(e => Promise.reject(inlineError.text = e))
            .finally(() => busy = false)
    }
}