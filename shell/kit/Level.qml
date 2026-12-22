import QtQuick
import qs

// Sound, right now. Each value is 0 to 1.
Row {
    id: root

    property var values: [0.5, 1, 0.65, 0.85]

    height: Spec.levelHeight
    spacing: Spec.levelGap

    Repeater {
        model: root.values.length

        Rectangle {
            required property int index

            anchors.bottom: parent?.bottom
            width: Spec.levelWidth
            height: Math.max(width, Spec.levelHeight * root.values[index])
            radius: width / 2
            color: root.enabled ? Livery.textPrimary : Livery.textDisabled
        }
    }
}
