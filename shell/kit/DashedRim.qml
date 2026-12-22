import QtQuick
import QtQuick.Shapes
import Quickshell
import qs

// One dashed line around a surface.
Shape {
    id: root

    readonly property var look: Look.of(QsWindow.window)

    property color color: root.look.textDisabled
    property real radius: Spec.menuRadius

    preferredRendererType: Shape.CurveRenderer

    ShapePath {
        strokeColor: root.color
        strokeWidth: Spec.line
        strokeStyle: ShapePath.DashLine
        dashPattern: [Spec.dropDash, Spec.dropDash]
        fillColor: "transparent"

        PathRectangle {
            x: Spec.line / 2
            y: Spec.line / 2
            width: root.width - Spec.line
            height: root.height - Spec.line
            radius: root.radius
        }
    }
}
