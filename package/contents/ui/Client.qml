import QtQuick
import QtWebSockets

import "components"
import "../code/services.mjs" as Services
import "../code/polyfills.js" as Polyfills // qmllint disable unused-imports

BaseObject {
    property string baseUrl
    property string token
    property string errorString
    readonly property alias ready: ws.ready
    readonly property var subscribeEntities: ws.subscribeEntities
    readonly property var callService: ws.callService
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
            const msg = JSON.parse(message)
            switch (msg.type) {
                case 'auth_required': auth(token); break;
                case 'auth_ok': ready = true; break;
                case 'auth_invalid': terminate({ code: msg.type, message: msg.messgae }); break;
                case 'event': notifyStateUpdate(msg); break;
                case 'result': handleResult(msg); break;
            }
        }

        onErrorStringChanged: () => errorString && error(errorString)

        function reconnect() {
            connect = false
            connect = true
        }

        function terminate(reason = { code: 'connection_lost', message: 'Connection lost' }) {
            connect = false
            error(reason.message)
            rejectPromises(reason)
        }

        function rejectPromises(reason) {
            promises.forEach(p => p.reject(reason))
            promises.clear()
        }

        function handleResult(msg) {
            const p = promises.get(msg.id)
            if (!promises.delete(msg.id)) return
            return msg.success ? p.resolve(msg.result) : p.reject(msg.error)
        }

        function auth(token) {
            send({ type: "auth", "access_token": token })
        }

        function notifyStateUpdate(msg) {
            return subscriptions.get(msg.id)?.callback?.(msg.event)
        }

        function subscribeEntities(entity_ids, callback) {
            if (!entity_ids) return
            return subscribe({ type: "subscribe_entities", entity_ids }, callback)
        }

        function subscribe(subscriptionMessage, callback) {
            const subscriptionPayload = command(subscriptionMessage)
            subscriptions.set(subscriptionPayload.id, { callback, subscriptionPayload })
            return () => unsubscribe(subscriptionPayload.id)
        }

        function unsubscribe(subscription) {
            if(!subscriptions.has(subscription)) return
            return commandAsync({ type: "unsubscribe_events", subscription})
                .then(() => subscriptions.delete(subscription))
        }

        function callService({ domain, service, target } = {}, data) {
            return commandAsync({ type: "call_service", domain, service, service_data: data, target })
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

        function ping() {
            return command({ type: "ping" }, false)
        }

        function commandAsync(message) {
            const { id } = command(message)
            if (!promises.has(id)) promises.set(id, Promise.withResolvers())
            return promises.get(id).promise
        }

        function command(message, enqueue = true) {
            const payload = Object.assign({ id: ++messageCounter }, message)
            if (ready) send(payload)
            else {
                const key = JSON.stringify(message)
                if (queue.has(key)) return queue.get(key)
                queue.set(key, payload)
            }
            return payload
        }

        onReadyChanged: {
            if(!ready) return
            flushQueue()
            restoreSubscriptions()
        }

        function flushQueue() {
            queue.forEach((message, key) => {
                send(message)
                queue.delete(key)
            })
        }

        function restoreSubscriptions() {
            subscriptions.forEach(({ subscriptionPayload }) => send(subscriptionPayload ))
        }

        function send(message) {
            sendTextMessage(JSON.stringify(message))
        }

        function unsubscribeAll() {
            subscriptions.forEach((_,k) => unsubscribe(k))
        }

        Component.onDestruction: unsubscribeAll()
    }
}