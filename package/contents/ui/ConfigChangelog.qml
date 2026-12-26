import QtQuick

import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.ScrollViewKCM {
    property var releases
    property string error

    view: Kirigami.CardsListView {
        model: releases
        delegate: Kirigami.AbstractCard {
            id: delegate
            contentItem: Column {
                spacing: Kirigami.Units.largeSpacing
                Kirigami.Heading {
                    level: 2
                    text: modelData.name
                }
                Kirigami.Separator { width: parent.width }
                Kirigami.SelectableLabel {
                    width: parent.width
                    wrapMode: Text.WordWrap
                    textFormat: Text.MarkdownText
                    text: modelData.body
                }
            }
        }

        Kirigami.LoadingPlaceholder {
            anchors.centerIn: parent
            visible: !releases || error
            progressBar.visible: !error
            icon.name: error ? "error" : "download"
            Binding on text { value: error; when: !!error }
        }
    }

    Component.onCompleted: getReleases().then(r => releases = r).catch(e => error = e)

    function getReleases() {
        const baseUrl = plasmoid.metaData.website.replace("github.com", "api.github.com/repos")
        return new Promise((resolve, reject) => {
            const req = new XMLHttpRequest()
            req.open("GET", baseUrl + "/releases", true)
            req.setRequestHeader("Accept", "application/json")
            req.responseType = "json"
            req.onerror = () => reject(i18n("Network error"))
            req.onload = (event) => req.status === 200 ? resolve(req.response) : reject(req.status)
            req.send()
        })
    }
}