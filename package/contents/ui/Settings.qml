pragma Singleton

import QtCore

Settings {
    location: StandardPaths.writableLocation(StandardPaths.ConfigLocation) + "/com.github.korapp.homeassistantrc"
    property bool experiments
    property bool itemAdvancedMode
    property bool notifications: true
}