import QtQuick
import Quickshell
import qs

// Several people, overlapping, then how many more.
Row {
    id: root

    readonly property var look: Look.of(QsWindow.window)

    property var people: [] // initials
    property int more: 0
    property color ground: root.look.bgPanel

    spacing: -Spec.avatarOverlap

    Repeater {
        model: root.people.concat(root.more > 0 ? ["+" + root.more] : [])

        Avatar {
            required property int index
            required property string modelData
            cut: true
            mono: index === root.people.length
            ground: root.ground
            initials: modelData
        }
    }
}
