import QtQuick
import Quickshell
import qs

// Time of day: 24 ticks, any schedule. The hours between from and to are lit,
// and an hour only partly inside fills from the bottom. For the day so far, use
// to: hours gone, with the minutes as a fraction. A schedule may pass midnight.
Item {
    id: root

    readonly property var look: Look.of(QsWindow.window)

    property real from: 0
    property real to: 0
    property color lit: root.look.textPrimary
    property color unlit: root.look.lineDefault
    property color mark: root.look.signalCaution // hour 16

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
            color: start ? root.mark : root.unlit

            Rectangle {
                anchors.bottom: parent.bottom
                width: parent.width
                height: parent.height * root.inside(tick.index)
                radius: parent.radius
                color: tick.start ? root.mark : root.lit
            }
        }
    }
}
