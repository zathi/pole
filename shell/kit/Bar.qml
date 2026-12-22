import QtQuick
import Quickshell
import qs

// How full something is. Progress is Sectors, never this.
Rectangle {
    id: root

    readonly property var look: Look.of(QsWindow.window)

    property real value: 0 // 0 to 1

    implicitWidth: Spec.sectorsWidth
    implicitHeight: Spec.bar
    radius: height / 2
    color: enabled ? root.look.bgHover : root.look.bgControl

    Rectangle {
        width: parent.width * Math.max(0, Math.min(1, root.value))
        height: parent.height
        radius: parent.radius
        color: root.enabled ? root.look.textPrimary : root.look.textDisabled
    }
}
