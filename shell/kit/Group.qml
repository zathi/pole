import QtQuick
import Quickshell
import qs

// Settings that belong together, one SettingRow each.
Rectangle {
    id: root

    readonly property var look: Look.of(QsWindow.window)

    default property alias rows: column.data

    implicitWidth: column.implicitWidth
    implicitHeight: column.implicitHeight
    radius: Spec.groupRadius
    color: root.look.bgGroup

    Column {
        id: column
        width: parent.width
    }
    Repeater {
        model: column.visibleChildren.length

        Rectangle {
            required property int index

            y: column.visibleChildren[index]?.y ?? 0
            width: root.width
            height: Spec.line
            color: root.look.lineSubtle
            visible: index > 0
        }
    }
}
