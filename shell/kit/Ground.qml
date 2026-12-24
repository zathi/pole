import QtQuick
import qs

// What a tile is filled with: a light from its top right corner, and one along its top
// edge. Flat in light and in high contrast. The only place that says it. Alone it has no
// line and no shadow: that is TileSurface.
ShaderEffect {
    id: root

    property color color: "transparent" // anything else is flat, as under the pointer
    property real radius: 0
    property real topLeftRadius: radius
    property real topRightRadius: radius
    property real bottomRightRadius: radius
    property real bottomLeftRadius: radius
    // A piece of something larger has the light of the whole, in its own coordinates
    property rect whole: Qt.rect(0, 0, width, height)

    readonly property bool plain: color.a > 0
    readonly property bool lit: !plain && Livery.theme !== "light" && Livery.theme !== "high-contrast"
    readonly property color flat: plain ? color : Livery.theme === "light" ? Livery.bgPanel : Livery.bgGroup

    // for the shader
    readonly property size size: Qt.size(width, height)
    readonly property vector4d corners: Qt.vector4d(topLeftRadius, topRightRadius, bottomRightRadius, bottomLeftRadius)
    readonly property vector4d area: Qt.vector4d(whole.x, whole.y, whole.width, whole.height)
    readonly property vector4d light: Spec.tileLight
    readonly property real turn: Spec.tileLightTurn
    readonly property color near: lit ? Livery.bgHover : flat
    readonly property color mid: lit ? Livery.bgControl : flat
    readonly property color far: lit ? Livery.bgGroup : flat
    // the lower pieces of a whole have none
    readonly property color edge: Qt.alpha(Livery.textPrimary, !lit ? 0
        : Spec.tileEdge * Math.max(0, Math.min(1, 1 + (whole.y + Spec.line) / Spec.tileEdgeReach)))

    fragmentShader: Qt.resolvedUrl("ground.frag.qsb") // or it is looked for beside whoever uses this
}
