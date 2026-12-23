import QtQuick
import Quickshell
import qs

// How far along, always in three parts. Past `high` it is lit in another colour.
Item {
    id: root

    readonly property var look: Look.of(QsWindow.window)

    property real value: 0 // 0 to 1
    property color lit: root.look.textPrimary
    property color unlit: root.look.lineDefault
    property real high: 1 // 0 to 1; 1 is nowhere
    property color over: root.look.signalCaution
    property real gap: Spec.sectorGap
    property real radius: Spec.sectorRadius

    readonly property real sector: (width - 2 * gap) / 3

    implicitWidth: Spec.sectorsWidth
    implicitHeight: Spec.sectorHeight

    Repeater {
        model: 3

        Rectangle {
            id: track

            required property int index
            readonly property real fill: part(root.value)
            readonly property real calm: Math.min(fill, part(root.high))

            function part(value: real): real {
                return Math.max(0, Math.min(1, value * 3 - index));
            }

            x: index * (root.sector + root.gap)
            width: root.sector
            height: root.height
            radius: root.radius
            color: root.unlit

            // cut square where the light ends, round at the sector's own ends
            Lit {
                to: track.calm
                color: root.lit
            }
            Lit {
                from: track.calm
                to: track.fill
                color: root.over
            }
        }
    }

    // a part of a sector, from 0 to 1
    component Lit: Item {
        id: lit

        property real from: 0
        property real to
        property alias color: light.color

        x: parent.width * from
        width: parent.width * (to - from)
        height: parent.height
        clip: true

        Rectangle {
            id: light
            x: -lit.x
            width: lit.parent.width
            height: lit.height
            radius: lit.parent.radius
        }
    }
}
