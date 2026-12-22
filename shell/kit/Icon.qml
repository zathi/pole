import QtQuick
import QtQuick.Shapes
import qs

// One of livery's glyphs, by the name in Glyphs.qml. It names a thing; its state
// is a point beside it, never a colour.
Item {
    id: root

    property string name
    property color color: Livery.textPrimary
    property real size: Spec.icon
    property real line: size > Spec.icon ? Spec.glyphLine : Spec.glyphLineSmall
    readonly property var glyph: Glyphs.paths[name] ?? ["", ""]

    implicitWidth: size
    implicitHeight: size

    Shape {
        width: Spec.glyphGrid
        height: Spec.glyphGrid
        scale: root.size / Spec.glyphGrid
        transformOrigin: Item.TopLeft
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: root.color
            strokeWidth: root.line
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            PathSvg { path: root.glyph[0] }
        }
        ShapePath {
            strokeColor: "transparent"
            strokeWidth: -1
            fillColor: root.color
            PathSvg { path: root.glyph[1] }
        }
    }
}
