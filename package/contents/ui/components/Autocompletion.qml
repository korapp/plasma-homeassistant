import QtQuick
import QtQuick.Controls

Popup {
    property TextField target: parent
    property Item container: target.parent
    property var model

    function getModel() {
        return model.filter(i => textMaches(i, target.text))
    }

    function textMaches(text, search) {
        return !!text && text.toLowerCase().includes(search.toLowerCase())
    }

    function accept(index) {
        if (~index) target.text = list.model[index]
        close()
    }

    onTargetChanged: {
        if (!target) return
        target.pressed.connect(open)
        target.accepted.connect(() => accept(list.currentIndex))
        target.Keys.onUpPressed.connect(list.decrementCurrentIndex)
        target.Keys.onDownPressed.connect(list.incrementCurrentIndex)
        target.Keys.onTabPressed.connect(() => list.count && (target.text = list.model[list.currentIndex || 0]))
    }

    y: target.mapToItem(container, 0, target.height).y
    width: target.width
    padding: 1
    height: Math.min(contentHeight, container.height - y)
    onClosed: target.focus = false

    contentItem: ScrollView {
        ListView {
            id: list
            clip: true
            model: visible ? getModel() : null
            highlightMoveDuration: 0
            delegate: ItemDelegate {
                width: ListView.view.width
                text: modelData
                highlighted: ListView.isCurrentItem
                onClicked: accept(index)
            }
        }
    }
}