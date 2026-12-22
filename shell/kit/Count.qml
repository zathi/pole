import QtQuick
import qs

// How many: up to three points, then a number.
Row {
    id: root

    property int count: 0
    property color flag: Livery.signalAsk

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
        color: Livery.textTertiary
        text: "+" + (root.count - Spec.countMax)
        visible: root.count > Spec.countMax
    }
}
