import QtQuick
import QtQuick.Shapes
import qs
import qs.kit
import qs.kit as Kit
import qs.island

// A player's button: play is chalk, the others sit on the group ground.
Control {
    id: root

    property string glyph
    property string name
    property bool primary: false
    property bool lit: true // shuffle is on

    // waiting for the kit, in the same line as its play and pause
    readonly property var paths: ({
        "next": "M4.5 5.3v9.4a0.9 0.9 0 0 0 1.4 0.75l7.2-4.7a0.9 0.9 0 0 0 0-1.5L5.9 4.55A0.9 0.9 0 0 0 4.5 5.3zM16 4.5v11",
        "previous": "M15.5 5.3v9.4a0.9 0.9 0 0 1-1.4 0.75l-7.2-4.7a0.9 0.9 0 0 1 0-1.5l7.2-4.7A0.9 0.9 0 0 1 15.5 5.3zM4 4.5v11",
        "shuffle": "M3 5.5h3l7 9h4M3 14.5h3l7-9h4M14.5 3L17 5.5L14.5 8M14.5 12L17 14.5L14.5 17"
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
    Icon {
        anchors.centerIn: parent
        name: root.paths[root.glyph] ? "" : root.glyph
        color: root.ink
    }
    Shape {
        width: Kit.Spec.glyphGrid
        height: Kit.Spec.glyphGrid
        anchors.centerIn: parent
        scale: Kit.Spec.icon / Kit.Spec.glyphGrid
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: root.ink
            strokeWidth: Kit.Spec.glyphLineSmall
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            PathSvg { path: root.paths[root.glyph] ?? "" }
        }
    }
}
