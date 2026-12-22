import QtQuick
import Quickshell
import qs

// How far along, always in three parts.
Item {
    id: root

    readonly property var look: Look.of(QsWindow.window)

    property real value: 0 // 0 to 1
    property color lit: root.look.textPrimary
    property color unlit: root.look.lineDefault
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
            readonly property real fill: Math.max(0, Math.min(1, root.value * 3 - index))

            x: index * (root.sector + root.gap)
            width: root.sector
            height: root.height
            radius: root.radius
            color: root.unlit

            // cut square where the light ends, round at the sector's own ends
            Item {
                width: track.width * track.fill
                height: track.height
                clip: true

                Rectangle {
                    width: track.width
                    height: track.height
                    radius: track.radius
                    color: root.lit
                }
            }
        }
    }
}
