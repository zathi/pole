import QtQuick
import QtQuick.Shapes
import qs
import qs.kit as Kit

// How strong a wi-fi is: an arc for each third, over a point.
Shape {
    id: root

    property real strong: 0 // 0 to 1
    property bool on: true // off, none of it is lit
    property real line: Kit.Spec.glyphLine
    property color lit: Livery.textPrimary
    property color unlit: Livery.textDisabled
    readonly property real k: width / Kit.Spec.glyphGrid

    preferredRendererType: Shape.CurveRenderer
    Accessible.role: Accessible.Graphic
    Accessible.name: `Signal, ${Math.round(100 * strong)}%`

    component Arc: ShapePath {
        property real from
        strokeColor: root.on && root.strong > from ? root.lit : root.unlit
        strokeWidth: root.line
        fillColor: "transparent"
        capStyle: ShapePath.RoundCap
        scale: Qt.size(root.k, root.k)
    }
    Arc { from: 0.66; PathSvg { path: "M3 8a10 10 0 0 1 14 0" } }
    Arc { from: 0.33; PathSvg { path: "M5.5 10.8a6.5 6.5 0 0 1 9 0" } }
    Arc { from: 0; PathSvg { path: "M8 13.6a3 3 0 0 1 4 0" } }
    ShapePath {
        scale: Qt.size(root.k, root.k)
        strokeWidth: -1
        fillColor: root.on ? root.lit : root.unlit
        PathSvg { path: "M9 16.2a1 1 0 1 0 2 0a1 1 0 1 0 -2 0z" }
    }
}
