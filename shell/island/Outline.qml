import QtQuick
import QtQuick.Shapes
import qs.island

// The island's outline as a path. hang goes from 0, a pill with round corners,
// to 1, where its top corners are ears that melt into the edge of the screen.
// grow moves the line out (or in) without changing its shape.
ShapePath {
    id: root

    property real w: 0
    property real h: 0
    property real r: 0
    property real hang: 0
    property real grow: 0
    property bool open: false // leaves the edge of the screen out: the three free sides

    // the top corners: round above 0, an ear below
    readonly property real bend: r + (-Spec.ear - r) * hang
    readonly property bool round: bend >= 0
    readonly property real top: Math.max(0, round ? bend + grow : -bend - grow)
    readonly property real low: Math.max(0, r + grow)

    readonly property real x0: -grow
    readonly property real x1: w + grow
    readonly property real y0: round ? -grow : 0
    readonly property real y1: h + grow

    strokeColor: "transparent"
    strokeWidth: -1
    fillColor: "transparent"
    capStyle: ShapePath.FlatCap
    joinStyle: ShapePath.RoundJoin

    startX: round ? x1 - top : x1 + top
    startY: y0
    PathArc {
        x: root.x1
        y: root.y0 + root.top
        radiusX: root.top
        radiusY: root.top
        direction: root.round ? PathArc.Clockwise : PathArc.Counterclockwise
    }
    PathLine { x: root.x1; y: root.y1 - root.low }
    PathArc { x: root.x1 - root.low; y: root.y1; radiusX: root.low; radiusY: root.low }
    PathLine { x: root.x0 + root.low; y: root.y1 }
    PathArc { x: root.x0; y: root.y1 - root.low; radiusX: root.low; radiusY: root.low }
    PathLine { x: root.x0; y: root.y0 + root.top }
    PathArc {
        x: root.round ? root.x0 + root.top : root.x0 - root.top
        y: root.y0
        radiusX: root.top
        radiusY: root.top
        direction: root.round ? PathArc.Clockwise : PathArc.Counterclockwise
    }
    PathLine {
        x: root.open && !root.round ? root.x0 - root.top : root.startX
        y: root.y0
    }
}
