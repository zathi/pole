import QtQuick
import Quickshell
import qs

// A floating panel's ground: shadow, hairline and fill.
Item {
    id: root

    readonly property var look: Look.of(QsWindow.window)

    property real radius: Livery.radiusCard
    property color color: root.look.bgPanel
    property var elevation: Livery.elevationFloating

    Elevation {
        anchors.fill: parent
        radius: root.radius
        elevation: root.elevation
    }
    Rectangle {
        anchors.fill: parent
        radius: root.radius
        color: root.color
    }
}
