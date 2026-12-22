import QtQuick
import Quickshell
import qs

// How many: up to three points, then a number.
Row {
    id: root

    readonly property var look: Look.of(QsWindow.window)

    property int count: 0
    property color flag: root.look.signalAsk

    spacing: Livery.spaceChip

    Repeater {
        model: Math.min(Spec.countMax, root.count)

        Point {
            anchors.verticalCenter: parent.verticalCenter
            flag: root.flag
        }
    }
    Label {
        anchors.verticalCenter: parent.verticalCenter
        type: Livery.typeLabelPointer
        font.letterSpacing: 0
        color: root.look.textTertiary
        text: "+" + (root.count - Spec.countMax)
        visible: root.count > Spec.countMax
    }
}
