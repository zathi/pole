import QtQuick
import Quickshell
import qs

// Sound, right now. Each value is 0 to 1.
Row {
    id: root

    readonly property var look: Look.of(QsWindow.window)

    property var values: [0.5, 1, 0.65, 0.85]
    property color ink: root.enabled ? root.look.textPrimary : root.look.textDisabled // of the bars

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
            color: root.ink
        }
    }
}
