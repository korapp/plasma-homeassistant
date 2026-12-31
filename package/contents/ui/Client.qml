import QtQuick
import QtWebSockets

import "components"
import "../code/icons.mjs" as Icons
import "../code/services.mjs" as Services
import "../code/polyfills.js" as Polyfills // qmllint disable unused-imports

BaseObject {
    property string baseUrl
    property string token
    property string errorString
    readonly property alias ready: ws.ready
    readonly property var subscribeEntities: ws.subscribeEntities
    readonly property var callService: ws.callService
    readonly property var getIcons: ws.getIcons
    readonly property var getServices: ws.getServices
    readonly property var getStates: ws.getStates
    readonly property var getTranslations: ws.getTranslations

    Connections {
        target: ws
        function onError(msg) { errorString = msg }
        function onReadyChanged() { ws.ready && (errorString = "") }
    }

    Timer {
        id: pingPongTimer
        interval: 30000
        running: ws.active && ws.status
        repeat: true
        property bool waiting
        onTriggered: {
            if (waiting || !ws.open) {
                ws.reconnect()
            } else {
                ws.ping()
            }
            waiting = !waiting
        }
        function reset() {
            waiting = false
            restart()
        }
    }

    WebSocket {
        id: ws
        active: connect && baseUrl && token
        url: baseUrl.replace("http", "ws") + "/api/websocket"
        property bool connect: true
        property bool ready
        property int messageCounter
        property var subscriptions: new Map()
        property var promises: new Map()
        property var queue: new Map()
        readonly property bool open: status === WebSocket.Open
        signal error(string msg)

        onOpenChanged: ready = false

        onTextMessageReceived: message => {
            pingPongTimer.reset()
            const data = JSON.parse(message)
            const messages = Array.isArray(data) ? data : [data]
            for (const m of messages) {
                if (m.type in handlers) handlers[m.type](m)
            }
        }

        readonly property var handlers: ({
            auth_required: () => send({ type: "auth", access_token: token }),
            auth_ok() {
                ready = true
                flushQueue()
                restoreSubscriptions()
            },
            auth_invalid: ({ type, message }) => terminate({ code: type, message }),
            event: msg => subscriptions.get(msg.id)?.callback?.(msg.event),
            result(msg) {
                const p = promises.get(msg.id)
                if (!promises.delete(msg.id)) return
                return msg.success ? p.resolve(msg.result) : p.reject(msg.error)
            }
        })

        onErrorStringChanged: () => errorString && error(errorString)

        function reconnect() {
            connect = false
            connect = true
        }

        function terminate(reason = { code: "connection_lost", message: "Connection lost" }) {
            connect = false
            error(reason.message)
            rejectPromises(reason)
        }

        function rejectPromises(reason) {
            promises.forEach(p => p.reject(reason))
            promises.clear()
        }

        function subscribeEntities(entity_ids, callback) {
            if (!entity_ids) return
            return subscribe({ type: "subscribe_entities", entity_ids }, callback)
        }

        function subscribe(subscriptionMessage, callback) {
            const payload = command(subscriptionMessage)
            subscriptions.set(payload.id, { callback, payload })
            return () => unsubscribe(payload.id)
        }

        function unsubscribe(subscription) {
            if (!subscriptions.has(subscription)) return Promise.resolve()
            return commandAsync({ type: "unsubscribe_events", subscription})
                .then(() => subscriptions.delete(subscription))
        }

        function callService({ domain, service, target, data } = {}, extData) {
            return commandAsync({ type: "call_service", domain, service, service_data: Object.assign({}, data, extData), target })
        }

        function getIcons(category, integration) {
            return commandAsync({ type: "frontend/get_icons", category, integration })
                .then(Icons.fromObject)
        }

        function getStates(entities) {
            return commandAsync({ type: "get_states" })
                .then(s => entities ? s.filter(e => entities.includes(e.entity_id)) : s)
        }

        function getServices() {
            return commandAsync({ type: "get_services" }).then(Services.fromObject)
        }

        function getTranslations(language, category, integration) {
            return commandAsync({ type: "frontend/get_translations", category, language, integration })
        }

        function sendSupportedFeatures(features) {
            return command({ type: "supported_features", features })
        }

        function ping() {
            return command({ type: "ping" })
        }

        function commandAsync(message) {
            return promises.getOrInsert(command(message).id, Promise.withResolvers()).promise
        }

        function command(message) {
            const payload = Object.assign({ id: ++messageCounter }, message)
            if (!ready) return queue.getOrInsert(JSON.stringify(message), payload)
            send(payload)
            return payload
        }

        function flushQueue() {
            queue.forEach(send)
            queue.clear()
        }

        function restoreSubscriptions() {
            subscriptions.forEach(s => send(s.payload))
        }

        function send(message) {
            sendTextMessage(JSON.stringify(message))
        }

        function unsubscribeAll() {
            subscriptions.forEach((_,k) => unsubscribe(k))
        }

        Component.onCompleted: sendSupportedFeatures({ coalesce_messages: 1 })
        Component.onDestruction: unsubscribeAll()
    }
}