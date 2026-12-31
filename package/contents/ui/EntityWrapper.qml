import QtQuick
import QtQuick.Effects

import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami
import org.kde.ksvg as KSvg

import "../code/color.js" as Color

MouseArea {
    id: control
    clip: true
    enabled: !!actions.length
    hoverEnabled: true
    property bool flat: true
    property bool showBackground
    property bool entityColorAccent
    property alias tooltipTitle: tooltip.mainText
    readonly property var actions: actionLoaders.filter(l => l.item)
    default property alias content: socket.children
    property bool pending

    Kirigami.Theme.inherit: flat
    Kirigami.Theme.colorSet: Kirigami.Theme.Button

    Item {
        id: socket
        anchors.fill: control
        property alias background: bgLoader.item

        Loader {
            id: bgLoader
            active: showBackground
            sourceComponent: Item {
                height: control.height
                width: control.width

                KSvg.FrameSvgItem {
                    anchors.fill: parent
                    imagePath: "widgets/button"
                    prefix: ["toolbutton-normal", "normal"]
                    visible: !flat
                }

                KSvg.FrameSvgItem {
                    id: surfacePressed
                    anchors.fill: parent
                    imagePath: "widgets/button"
                    prefix: ["toolbutton-pressed", "pressed"]
                    opacity: model.active ? 0.5 : 0
                    Behavior on opacity {
                        enabled: Kirigami.Units.shortDuration > 0
                        NumberAnimation { duration: Kirigami.Units.shortDuration; easing.type: Easing.OutQuad }
                    }
                }

                KSvg.FrameSvgItem {
                    anchors.fill: parent
                    imagePath: "widgets/button"
                    prefix: ["toolbutton-hover", "normal"]
                    visible: control.hoverEnabled && control.containsMouse
                }
            }
        }
    }

    PlasmaCore.ToolTipArea {
        id: tooltip
        anchors.fill: parent
        subText: actions.map(c => c.item.tip).join("\n")
    }

    function format(underscoredText) {
        return underscoredText && underscoredText.replace(/_/g, ' ')
    }

    function callService(...args) {
        pending = true
        return ha.callService(...args).finally(() => pending = false)
    }

    function describe({ service, target }) {
        return [format(service), entity_id !== target.entity_id && target.entity_id].filter(Boolean).join(" ")
    }

    readonly property list<Loader> actionLoaders: [
        Loader {
            active: !!default_action
            sourceComponent: Component {
                Connections {
                    readonly property string tip: `Click to ${describe(default_action)}`
                    target: control
                    function onClicked() {
                        callService(default_action)
                    }
                }
            }
        },
        Loader {
            active: !!dclick_action
            sourceComponent: Component {
                Connections {
                    readonly property string tip: `Double click to ${describe(dclick_action)}`
                    target: control
                    function onDoubleClicked() {
                        callService(dclick_action)
                    }
                }
            }
        },
        Loader {
            active: model.active && !!scroll_action
            anchors.fill: parent
            parent: socket.background || socket
            sourceComponent: Component {
                Item {
                    readonly property string tip: `Scroll to adjust ${format(scroll_action.data_field)}`
                    property var mapper: { mapper = store.getFieldScrollMapper(scroll_action, attributes) }
                    readonly property real attributeBasedPosition: mapper.normalize(attributes[mapper.attribute])
                    readonly property real scrollStep: plasmoid.configuration.scrollStep
                    readonly property int qtAngleDeltaPerStep: 120
                    property real position
                    onAttributeBasedPositionChanged: if (!pending || !wheel.active) position = attributeBasedPosition

                    WheelHandler {
                        id: wheel
                        acceptedDevices: PointerDevice.TouchPad | PointerDevice.Mouse
                        activeTimeout: 0.5
                        orientation: Qt.Vertical | Qt.Horizontal
                        onWheel: e => {
                            const delta = (e.inverted ? -1 : 1) * (e.angleDelta.y || -e.angleDelta.x)
                            const p = position + (Math.abs(delta) < qtAngleDeltaPerStep
                                ? delta / qtAngleDeltaPerStep * scrollStep
                                : scrollStep * Math.sign(delta))
                            position = p > 1 ? 1 : p < 0 ? 0 : p
                        }
                        onActiveChanged: !active && callService(scroll_action, { [scroll_action.data_field]: mapper.denormalize(position) })
                    }
                    Rectangle {
                        visible: control.showBackground
                        radius: 3
                        x: 1
                        y: 1
                        height: parent.height - 2 * y
                        width: position * (parent.width - 2 * x)
                        color: Kirigami.Theme.highlightColor
                        opacity: 0.6
                        layer.enabled: !flat
                        layer.effect: MultiEffect {
                            shadowEnabled: true
                            shadowOpacity: 0.5
                        }
                    }
                }
            }
        }
    ]

    Binding {
        when: !!entityColorAccent
        readonly property var entityColor: Color.fromEntity(model)
        socket {
            Kirigami.Theme.inherit: false
            Kirigami.Theme.highlightColor: entityColor || Kirigami.Theme.highlightColor
            Kirigami.Theme.textColor: (model.active && Color.haveSimilarLightness(entityColor, Kirigami.Theme.textColor))
                    ? Kirigami.Theme.backgroundColor : Kirigami.Theme.textColor
        }
    }
}