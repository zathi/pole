import QtQuick
import Quickshell
import qs

// Rows that belong together, with a line between them.
Rectangle {
    id: root

    readonly property var look: Look.of(QsWindow.window)

    default property alias rows: column.data

    implicitWidth: column.implicitWidth + 2 * Spec.wellPadding
    implicitHeight: column.implicitHeight
    radius: Livery.radiusControlL
    color: root.look.bgGroup

    Column {
        id: column
        x: Spec.wellPadding
        width: parent.width - 2 * Spec.wellPadding
    }

    Repeater {
        model: column.visibleChildren.length

        Rectangle {
            required property int index

            x: Spec.wellPadding
            y: column.visibleChildren[index]?.y ?? 0
            width: column.width
            height: Spec.line
            color: root.look.lineSubtle
            visible: index > 0
        }
    }
}
