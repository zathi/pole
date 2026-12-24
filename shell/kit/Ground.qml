import QtQuick
import Quickshell
import qs

// What a tile is filled with: a light from its top right corner, and one along its top
// edge. Flat in light and in high contrast. The only place that says it. Alone it has no
// line and no shadow: that is TileSurface.
ShaderEffect {
    id: root

    property var look: Look.of(QsWindow.window) // whose colours: the window's, or a theme that is only drawn
    property color color: "transparent" // anything else is flat, as under the pointer
    property real radius: 0
    property real topLeftRadius: radius
    property real topRightRadius: radius
    property real bottomRightRadius: radius
    property real bottomLeftRadius: radius
    // A piece of something larger has the light of the whole, in its own coordinates
    property rect whole: Qt.rect(0, 0, width, height)

    readonly property bool plain: color.a > 0
    readonly property bool lit: !plain && Look.lit(look)
    readonly property color flat: plain ? color : Look.theme(look) === "light" ? look.bgPanel : look.bgGroup

    // for the shader
    readonly property size size: Qt.size(width, height)
    readonly property vector4d corners: Qt.vector4d(topLeftRadius, topRightRadius, bottomRightRadius, bottomLeftRadius)
    readonly property vector4d area: Qt.vector4d(whole.x, whole.y, whole.width, whole.height)
    readonly property vector4d light: Spec.tileLight
    readonly property real turn: Spec.tileLightTurn
    readonly property color near: lit ? look.bgHover : flat
    readonly property color mid: lit ? look.bgControl : flat
    readonly property color far: lit ? look.bgGroup : flat
    // the lower pieces of a whole have none
    readonly property color edge: Qt.alpha(look.textPrimary, !lit ? 0
        : Spec.tileEdge * Math.max(0, Math.min(1, 1 + (whole.y + Spec.line) / Spec.tileEdgeReach)))

    fragmentShader: Qt.resolvedUrl("ground.frag.qsb") // or it is looked for beside whoever uses this
}
