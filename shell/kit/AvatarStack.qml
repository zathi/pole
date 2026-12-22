import QtQuick
import qs

// Several people, overlapping, then how many more.
Row {
    id: root

    property var people: [] // initials
    property int more: 0
    property color ground: Livery.bgPanel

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
