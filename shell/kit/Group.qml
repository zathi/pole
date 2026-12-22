import QtQuick
import qs

// Settings that belong together, one SettingRow each.
Rectangle {
    id: root

    default property alias rows: column.data

    implicitWidth: column.implicitWidth
    implicitHeight: column.implicitHeight
    radius: Spec.groupRadius
    color: Livery.bgGroup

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
            color: Livery.lineSubtle
            visible: index > 0
        }
    }
}
