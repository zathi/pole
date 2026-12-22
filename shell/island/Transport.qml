import QtQuick
import QtQuick.Shapes
import qs
import qs.kit
import qs.kit as Kit
import qs.island

// A player's button. livery has no glyphs for these yet, so they are plain
// solid shapes on its 20 px grid.
Control {
    id: root

    property string glyph
    property string name
    property bool primary: false
    property bool lit: true // shuffle is on

    readonly property var shapes: ({
        "play": "M6 3.5L16.5 10L6 16.5z",
        "pause": "M5 3.5h3.5v13H5zM11.5 3.5H15v13h-3.5z",
        "next": "M4 4L13 10L4 16zM14 4h2v12h-2z",
        "previous": "M16 4L7 10L16 16zM4 4h2v12H4z",
        "shuffle": ""
    })
    readonly property color ink: !enabled ? Dark.textDisabled
        : primary ? Dark.buttonPrimaryText : lit ? Dark.textPrimary : Dark.textTertiary

    implicitWidth: Spec.transport
    implicitHeight: Spec.transport
    Accessible.role: Accessible.Button
    Accessible.name: name

    Rectangle {
        anchors.fill: parent
        radius: root.radius
        color: root.primary && root.enabled ? (root.hovered || root.held ? Dark.textBody : Dark.buttonPrimaryBg)
            : root.hovered && !root.held ? Dark.bgHover : Dark.bgGroup
    }
    Shape {
        width: Kit.Spec.glyphGrid
        height: Kit.Spec.glyphGrid
        anchors.centerIn: parent
        scale: Spec.glyphSolid / Kit.Spec.glyphGrid
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeWidth: -1
            fillColor: root.ink
            PathSvg { path: root.shapes[root.glyph] ?? "" }
        }
        ShapePath {
            strokeColor: root.glyph === "shuffle" ? root.ink : "transparent"
            strokeWidth: Kit.Spec.glyphLine
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            PathSvg { path: root.glyph === "shuffle" ? "M3 5.5h3L13 14.5h4M3 14.5h3L13 5.5h4M14.5 3L17 5.5L14.5 8M14.5 12L17 14.5L14.5 17" : "" }
        }
    }
}
