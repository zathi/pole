import QtQuick
import qs

// Floats, and slides from the edge it belongs to.
Item {
    id: root

    property bool open: true
    property int edge: Qt.RightEdge
    property real radius: Livery.radiusCard
    default property alias content: body.data

    readonly property real travel: Spec.panelTravel * (1 - shown)
    property real shown: open ? 1 : 0

    opacity: shown
    visible: shown > 0
    transform: Translate {
        x: root.edge === Qt.LeftEdge ? -root.travel : root.edge === Qt.RightEdge ? root.travel : 0
        y: root.edge === Qt.TopEdge ? -root.travel : root.edge === Qt.BottomEdge ? root.travel : 0
    }

    Behavior on shown { Morph {} }

    Elevation {
        anchors.fill: parent
        radius: root.radius
        elevation: Livery.elevationFloating
    }

    Rectangle {
        id: body
        anchors.fill: parent
        radius: root.radius
        color: Livery.bgPanel
    }
}
