import QtQuick
import org.kde.plasma.configuration

ConfigModel {
    ConfigCategory {
        name: i18n("General")
        icon: "preferences-desktop-plasma"
        source: "ConfigGeneral.qml"
    }
    ConfigCategory {
        name: i18n("Items")
        icon: "view-list-details"
        source: "ConfigItems.qml"
        visible: !!plasmoid.configuration.url
    }
    ConfigCategory {
        name: i18n("Look")
        icon: "preferences-desktop-theme"
        source: "ConfigLook.qml"
    }
    ConfigCategory {
        name: i18n("What's New")
        icon: "news-subscribe"
        source: "ConfigChangelog.qml"
    }
}