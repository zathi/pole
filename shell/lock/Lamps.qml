import QtQuick
import QtQuick.Shapes
import qs
import qs.lock

// The island at rest, the same as on the desktop, with five lamps in it: they light
// one by one and go out together. Red is an exception to livery's rule, only here
Item {
    id: root

    required property int lit
    required property string output
    property real k: 1
    property real lamps: 1 // 0: only the island is left

    readonly property color on: Dark.signalCritical
    // The unlit red is not a token in livery yet. When it is, this is the only line to change.
    readonly property color off: Dark.bgDanger

    // its shape: what the island says of itself
    readonly property var rest: Shared.resting?.width ? Shared.resting : Spec.island
    readonly property bool hangs: Shared.hanging[output] ?? false
    readonly property real ear: hangs ? rest.ear * k : 0
    readonly property real radius: rest.radius * k

    // the body, without the ears
    implicitWidth: rest.width * k - 2 * ear
    implicitHeight: rest.height * k
    y: hangs ? 0 : rest.top * k
    Accessible.role: Accessible.Indicator
    Accessible.name: `${lit} of ${Spec.lamps} lights`

    component Ear: Shape {
        id: ear

        property bool flip: false

        width: root.ear
        height: root.ear
        x: flip ? root.width : -width
        visible: root.hangs
        preferredRendererType: Shape.CurveRenderer
        transform: Scale { xScale: ear.flip ? -1 : 1; origin.x: ear.width / 2 }

        ShapePath {
            fillColor: Dark.bgFloat
            strokeWidth: -1
            PathLine { x: root.ear; y: 0 }
            PathLine { x: root.ear; y: root.ear }
            PathArc { x: 0; y: 0; radiusX: root.ear; radiusY: root.ear; direction: PathArc.Counterclockwise }
        }
    }

    Ear {}
    Ear { flip: true }
    Rectangle {
        anchors.fill: parent
        color: Dark.bgFloat
        topLeftRadius: root.hangs ? 0 : root.radius
        topRightRadius: topLeftRadius
        bottomLeftRadius: root.radius
        bottomRightRadius: root.radius
        border.width: root.hangs ? 0 : 1
        border.color: Dark.lineHairline
    }
    Row {
        anchors.centerIn: parent
        spacing: Spec.lampGap * root.k
        opacity: root.lamps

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
