import QtQuick
import qs
import qs.lock

// Five lamps in the island: they light one by one and go out together. Red is an
// exception to livery's rule, only here.
Rectangle {
    id: root

    required property int lit
    property real k: 1

    readonly property color on: Dark.signalCritical
    // The unlit red is not a token in livery yet. When it is, this is the only line to change.
    readonly property color off: Dark.bgDanger

    implicitWidth: Spec.islandWidth * k
    implicitHeight: Spec.islandHeight * k
    radius: Spec.islandRadius * k
    color: Dark.bgFloat
    border.width: 1
    border.color: Dark.lineHairline
    Accessible.role: Accessible.Indicator
    Accessible.name: `${lit} of ${Spec.lamps} lights`

    Row {
        anchors.centerIn: parent
        spacing: Spec.lampGap * root.k

        Repeater {
            model: Spec.lamps

            Rectangle {
                required property int index
                width: Spec.lamp * root.k
                height: width
                radius: width / 2
                color: index < root.lit ? root.on : root.off
            }
        }
    }
}
