import QtQuick
import qs

// A floating panel's ground: shadow, hairline and fill.
Item {
    id: root

    property real radius: Livery.radiusCard
    property color color: Livery.bgPanel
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
