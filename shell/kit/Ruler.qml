import QtQuick
import qs

// Time of day: 24 ticks, any schedule. The hours between from and to are lit,
// and an hour only partly inside fills from the bottom. For the day so far, use
// to: hours gone, with the minutes as a fraction. A schedule may pass midnight.
Item {
    id: root

    property real from: 0
    property real to: 0
    property color lit: Livery.textPrimary
    property color unlit: Livery.lineDefault

    // how much of hour i is inside the schedule, 0 to 1
    function inside(i: int): real {
        const part = (a, b) => Math.max(0, Math.min(i + 1, b) - Math.max(i, a));
        return from <= to ? part(from, to) : part(from, 24) + part(0, to);
    }

    implicitWidth: 24 * Spec.tickWidth + 23 * Spec.tickGap
    implicitHeight: Spec.tickMajor

    Repeater {
        model: 24

        Rectangle {
            id: tick

            required property int index
            readonly property bool start: index === 16 // always yellow

            x: index * (root.width - Spec.tickWidth) / 23
            anchors.bottom: parent.bottom
            width: Spec.tickWidth
            height: index % 6 === 0 ? Spec.tickMajor : Spec.tickMinor
            radius: Spec.tickRadius
            color: start ? Livery.signalCaution : root.unlit

            Rectangle {
                anchors.bottom: parent.bottom
                width: parent.width
                height: parent.height * root.inside(tick.index)
                radius: parent.radius
                color: tick.start ? Livery.signalCaution : root.lit
            }
        }
    }
}
