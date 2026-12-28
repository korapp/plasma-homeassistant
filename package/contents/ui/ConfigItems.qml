import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

import "../code/model.mjs" as Model
import "components"
import "."

KCM.ScrollViewKCM {
    property string cfg_items
    property string cfg_autoBackupFile
    property int cfg_itemDisplayDefault
    property ListModel items: ListModel { dynamicRoles: true }
    property var services: ({})
    property var entities: ({})
    property var defaultIcons
    property bool busy: true
    property string error

    header: RowLayout {
        Label {
            text: i18nc("@label", "Global display mode")
            Layout.fillWidth: true
        }
        ConfigItemActionBar {
            actions: [
                DisplayToggle {
                    text: i18nc("@action", "Display in compact view")
                    icon.name: "window-minimize-pip"
                    mode: DisplayFilterModel.Compact
                },
                DisplayToggle {
                    text: i18nc("@action", "Display in full view")
                    icon.name: "window-restore-pip"
                    mode: DisplayFilterModel.Full
                }
            ]
            Layout.rightMargin: header.width - itemList.width + Kirigami.Units.smallSpacing
        }
    }

    component DisplayToggle: Kirigami.Action {
        property int mode
        checkable: true
        checked: cfg_itemDisplayDefault & mode
        onTriggered: setDisplayDefaultAndItems(mode, checked)
    }

    function setDisplayDefaultAndItems(flag, set) {
        cfg_itemDisplayDefault ^= flag
        for (let i = 0; i < items.count; i++) {
            const display = items.get(i).display
            items.setProperty(i, "display", set ? (display | flag) : (display & ~flag))
        }
        save()
    }

    actions: [
        Kirigami.Action {
            enabled: !busy
            icon.name: "list-add"
            text: i18nc("@action", "Add…")
            onTriggered: dh.openDialog(new Model.ConfigEntity())
        },
        Kirigami.Action {
            icon.name: "document-import"
            text: i18nc("@action", "Import…")
            displayHint: Kirigami.DisplayHint.AlwaysHide
            onTriggered: file.open().then(data => {
                setItems(data)
                save()
            })
        },
        Kirigami.Action {
            icon.name: "document-export"
            text: i18nc("@action", "Export…")
            displayHint: Kirigami.DisplayHint.AlwaysHide
            onTriggered: file.save(cfg_items)
            enabled: !!items.count
        },
        Kirigami.Action {
            icon.name: "backup"
            text: cfg_autoBackupFile ? i18nc("@action", "Auto backup to %1", cfg_autoBackupFile) : i18nc("@action", "Auto backup…")
            displayHint: Kirigami.DisplayHint.AlwaysHide
            checkable: true
            checked: !!cfg_autoBackupFile
            onToggled: {
                if (!checked) return cfg_autoBackupFile = null
                file.select().then(file => cfg_autoBackupFile = file)
            }
        }
    ]

    File {
        id: file
        defaultSuffix: "hapi"
        nameFilters: ["Home Assistant Plasma Items (*.hapi)"]
    }

    view: ListView {
        id: itemList
        model: Object.keys(entities).length ? items : []
        delegate: EntityListItem {}
        moveDisplaced: Transition {
            NumberAnimation { properties: "y"; duration: Kirigami.Units.longDuration }
        }
    }

    Kirigami.LoadingPlaceholder {
        anchors.centerIn: parent
        visible: busy || error
        progressBar.visible: !error
        icon.name: error ? "error" : "download"
        Binding on text { value: error; when: !!error }
    }

    Component.onCompleted: {
        setItems(cfg_items)
        init(ClientFactory.getClient(this, plasmoid.configuration.url))
    }

    function setItems(data) {
        const rawItems = JSON.parse(data) || []
        rawItems.forEach(item => items.append(new Model.ConfigEntity(item)))
    }

    function init(ha) {
        error = Qt.binding(() => ha.errorString)
        return Promise.all([ha.getStates().then(mapEntitiesById), ha.getServices(), ha.getIcons("entity_component")])
            .then(res => ([entities, services, defaultIcons] = res))
            .finally(() => busy = false)
    }

    component EntityListItem: Item { // Wrapper for ListItemDragHandle
        width: ListView.view.width
        implicitHeight: listItem.height
        ItemDelegate {
            id: listItem
            down: false
            width: parent.width
            readonly property var entity: entities[model.entity_id]
            function toggleDisplay(flag) {
                updateItem({ display: model.display ^ flag }, index)
            }
            contentItem: RowLayout {
                Kirigami.ListItemDragHandle {
                    listItem: listItem
                    listView: itemList
                    onMoveRequested: (oldIndex, newIndex) => items.move(oldIndex, newIndex, 1)
                    onDropped: save()
                }
                DynamicIcon {
                    name: model.icon || listItem.entity.attributes.icon || defaultIcons?.get(listItem.entity, model) || ''
                    Layout.preferredWidth: parent.height
                    Layout.preferredHeight: parent.height
                }
                Kirigami.TitleSubtitle {
                    title: model.name || listItem.entity?.attributes.friendly_name || 'Unknown'
                    subtitle: model.entity_id
                    Layout.fillWidth: true
                }
                ConfigItemActionBar {
                    actions: [
                        Kirigami.Action {
                            icon.name: 'edit-entry'
                            onTriggered: dh.openDialog(new Model.ConfigEntity(model), index)
                            text: i18nc("@action", "Edit")
                            visible: listItem.hovered
                        },
                        Kirigami.Action {
                            icon.name: 'delete'
                            onTriggered: removeItem(index)
                            text: i18nc("@action", "Delete")
                            visible: listItem.hovered
                        },
                        Kirigami.Action {
                            text: i18nc("@action", "Display in compact view")
                            icon.name: "window-minimize-pip"
                            checkable: true
                            checked: model.display & DisplayFilterModel.Compact
                            onTriggered: listItem.toggleDisplay(DisplayFilterModel.Compact)
                        },
                        Kirigami.Action {
                            text: i18nc("@action", "Display in full view")
                            icon.name: "window-restore-pip"
                            checkable: true
                            checked: model.display & DisplayFilterModel.Full
                            onTriggered: listItem.toggleDisplay(DisplayFilterModel.Full)
                        }
                    ]
                }
            }
        }
    }

    DialogHost {
        id: dh
        property var acceptedCallback
        standardButtons: Kirigami.Dialog.Ok | Kirigami.Dialog.Cancel
        buttonEnablement: [[Kirigami.Dialog.Ok, () => !!dialogContent?.item.entity_id]]
        onAccepted: acceptedCallback?.(dialogContent)
        footerLeadingComponent: Switch {
            text: i18nc("@action", "Advanced mode")
            checked: plasmoid.configuration.itemAdvancedMode
            onClicked: plasmoid.configuration.itemAdvancedMode = checked
        }

        ConfigItem {}

        function openDialog(item, index = -1) {
            title = item.name || item.entity_id || i18nc("@title", 'New')
            acceptedCallback = ({ item }) => ~index ? updateItem(item, index) : addItem(item)
            dh.show({ item })
        }
    }

    function save() {
        const array = []
        for (let i = 0; i < items.count; i++) {
            array.push(items.get(i))
        }
        cfg_items = JSON.stringify(array, (_, value) => value || (value === 0 ? 0 : undefined))
    }

    function removeItem(index) {
        if (index >= items.length || index < 0) return
        items.remove(index)
        save()
    }

    function addItem(item) {
        items.append(item)
        save()
    }

    function updateItem(item, index) {
        if (index >= items.length || index < 0) return
        items.set(index, item)
        save()
    }

    function mapEntitiesById(array) {
        return array.reduce((o, e) => (o[e.entity_id] = e,o), {})
    }

    function saveConfig() {
        if (cfg_autoBackupFile) {
            file.write(cfg_autoBackupFile, cfg_items)
        }
    }
}