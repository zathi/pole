import QtQuick
import Quickshell
import qs

// The surface every tile shares: shadow, line and fill. What is put in it stands on the fill.
Item {
    id: root

    property var look: Look.of(QsWindow.window)
    property real radius: Livery.radiusCard
    property color color: "transparent" // anything else is flat, as under the pointer
    property var elevation: Spec.floating(look)
    default property alias content: ground.data

    Elevation {
        anchors.fill: parent
        radius: root.radius
        elevation: root.elevation
    }
    Ground {
        id: ground
        anchors.fill: parent
        radius: root.radius
        look: root.look
        color: root.color
    }
}
