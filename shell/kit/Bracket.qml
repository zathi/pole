import QtQuick
import QtQuick.Shapes
import qs

// The one in force in a list. Goes at the left edge of its row.
Shape {
    id: root

    property color color: Livery.textPrimary
    readonly property real half: Spec.bracketLine / 2
    readonly property real arc: Spec.bracketRadius - half

    implicitWidth: Spec.bracketWidth
    implicitHeight: Livery.sizeHeightDense - 2 * Spec.bracketInset
    preferredRendererType: Shape.CurveRenderer

    ShapePath {
        strokeColor: root.color
        strokeWidth: Spec.bracketLine
        fillColor: "transparent"
        capStyle: ShapePath.FlatCap
        startX: root.width
        startY: root.half

        PathLine { x: Spec.bracketRadius; y: root.half }
        PathArc {
            x: root.half
            y: Spec.bracketRadius
            radiusX: root.arc
            radiusY: root.arc
            direction: PathArc.Counterclockwise
        }
        PathLine { x: root.half; y: root.height - Spec.bracketRadius }
        PathArc {
            x: Spec.bracketRadius
            y: root.height - root.half
            radiusX: root.arc
            radiusY: root.arc
            direction: PathArc.Counterclockwise
        }
        PathLine { x: root.width; y: root.height - root.half }
    }
}
