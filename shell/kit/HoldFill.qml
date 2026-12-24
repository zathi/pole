import QtQuick
import Quickshell
import qs

// How far a hold is, across the whole of what is held and inside its corners.
Item {
    id: root

    readonly property var look: Look.of(QsWindow.window)

    property real progress: 0
    property real radius: 0

    Item {
        width: parent.width * root.progress
        height: parent.height
        clip: true

        Rectangle {
            width: root.width
            height: root.height
            radius: root.radius
            color: Qt.alpha(root.look.signalCritical, Spec.holdOpacity)
        }
        Rectangle {
            // as tall as the shape is there
            readonly property real into: Math.max(0, root.radius - Math.min(x, root.width - x - width))
            x: parent.width - width
            y: root.radius - Math.sqrt(root.radius * root.radius - into * into)
            width: Math.min(Spec.holdEdge, parent.width)
            height: parent.height - 2 * y
            color: root.look.signalCritical
        }
    }
}
