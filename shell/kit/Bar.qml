import QtQuick
import qs

// How full something is. Progress is Sectors, never this.
Rectangle {
    id: root

    property real value: 0 // 0 to 1

    implicitWidth: Spec.sectorsWidth
    implicitHeight: Spec.bar
    radius: height / 2
    color: enabled ? Livery.bgHover : Livery.bgControl

    Rectangle {
        width: parent.width * Math.max(0, Math.min(1, root.value))
        height: parent.height
        radius: parent.radius
        color: root.enabled ? Livery.textPrimary : Livery.textDisabled
    }
}
