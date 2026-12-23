import QtQuick
import Quickshell
import qs
import qs.kit
import qs.settings

// Settings that belong together: a small name on top, and a SettingRow each.
Rectangle {
    id: root

    readonly property var look: Look.of(QsWindow.window)

    property string at: "left" // see Cards.qml
    property string label
    property string aside // small, across from the name
    property alias head: tail.data // or a control there
    default property alias rows: column.data
    readonly property bool headed: label !== "" || aside !== "" || tail.visibleChildren.length > 0

    width: parent?.width ?? 0
    implicitHeight: column.y + column.implicitHeight
    radius: Livery.radiusCard
    color: look.bgGroup

    component Small: Label {
        anchors.verticalCenter: parent.verticalCenter
        type: Livery.typeLabelPointer
        font.pixelSize: Livery.typeBodyPointer.size * grow
        font.letterSpacing: 0
        color: root.look.textTertiary
    }

    Item {
        id: top
        x: Livery.spacePanel
        width: parent.width - 2 * x
        height: Spec.cardHead
        visible: root.headed

        Small {
            anchors.left: parent.left
            anchors.right: tail.left
            anchors.rightMargin: Livery.spaceControls
            elide: Text.ElideRight
            text: root.label
        }
        Row {
            id: tail
            anchors.right: note.left
            anchors.verticalCenter: parent.verticalCenter
        }
        Small {
            id: note
            anchors.right: parent.right
            text: root.aside
        }
    }
    Column {
        id: column
        y: root.headed ? Spec.cardHead : 0
        width: parent.width
    }
    Repeater {
        model: column.visibleChildren.length

        Rectangle {
            required property int index

            y: column.y + (column.visibleChildren[index]?.y ?? 0)
            width: root.width
            height: Spec.line
            color: root.look.lineHairline
            visible: index > 0 && column.visibleChildren[index]?.sub !== true
        }
    }
}
