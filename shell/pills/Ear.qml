import QtQuick
import QtQuick.Shapes
import qs
import qs.pills

// The concave corner where a hanging pill melts into the edge of the screen.
// It fills towards its bottom left; mirrored, towards its bottom right.
Shape {
    id: root

    property bool mirrored: false
    property var ink: Livery

    width: Spec.ear
    height: Spec.ear
    visible: width > 0
    preferredRendererType: Shape.CurveRenderer
    transform: Scale {
        origin.x: root.width / 2
        xScale: root.mirrored ? -1 : 1
    }

    ShapePath {
        strokeWidth: -1
        fillColor: root.ink.bgFloat

        PathArc {
            x: root.width
            y: root.height
            radiusX: Math.max(0.01, root.width)
            radiusY: Math.max(0.01, root.height)
            direction: PathArc.Counterclockwise
        }
        PathLine { x: 0; y: root.height }
        PathLine { x: 0; y: 0 }
    }
}
