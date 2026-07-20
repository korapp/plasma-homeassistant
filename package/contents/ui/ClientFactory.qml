pragma Singleton

import QtQuick

import "components"

BaseObject {
    readonly property var _instances: new Map()
    readonly property Component clientComponent: Qt.createComponent("Client.qml")
    readonly property bool error: clientComponent.status === Component.Error
    readonly property var errorString: clientComponent.errorString

    Secrets {
        id: secrets
        readonly property var init: new Promise(resolve => onReady.connect(resolve))
        function getToken(url) {
            return init.then(() => get(url))
        }
    }

    function getClient(consumer, baseUrl) {
        if (!(consumer instanceof QtObject) || !baseUrl) return
        const instance = _findInstance(baseUrl) || _createClient(baseUrl)
        if (!_instances.has(consumer)) {
            consumer.Component.destruction.connect(() => _instances.delete(consumer))
        }
        _instances.set(consumer, instance)
        return instance
    }

    function test(baseUrl, token) {
        const client = clientComponent.createObject(null, { baseUrl, token })
        return new Promise((resolve, reject) => {
            client.readyChanged.connect(() => resolve([baseUrl, token]))
            client.errorStringChanged.connect(() => reject(client.errorString))
        }).finally(client.destroy)
    }

    function _createClient(baseUrl) {
        const client = clientComponent.createObject(null, { baseUrl })
        secrets.getToken(baseUrl).then(t => client.token = t)
        return client
    }

    function _findInstance(url) {
        return Array.from(_instances.values()).find(i => i.baseUrl === url)
    }
}