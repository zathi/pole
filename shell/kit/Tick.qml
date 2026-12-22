import QtQuick
import QtQuick.Shapes
import Quickshell
import qs

// The square of a checkbox: empty, ticked, or some of what it stands for.
Rectangle {
    id: root

    readonly property var look: Look.of(QsWindow.window)

    property bool on: false
    property bool some: false
    property bool error: false
    property color rest: root.look.bgControl
    readonly property bool lit: enabled && (on || some)

    implicitWidth: Spec.box
    implicitHeight: implicitWidth
    radius: Spec.boxRadius
    color: lit ? root.look.bgInverse : enabled ? rest : root.look.bgGroup
    border.width: lit ? 0 : Spec.line
    border.color: error ? root.look.signalCaution : enabled ? root.look.lineDefault : root.look.bgHover

    Shape {
        anchors.centerIn: parent
        width: Spec.boxTick
        height: Spec.boxTick
        visible: root.on && !root.some
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: root.enabled ? root.look.textInverse : root.look.textDisabled
            strokeWidth: Spec.boxTickLine
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            PathSvg { path: "M2.5 6.2l2.3 2.3 4.7-5" }
        }
    }
    Rectangle {
        anchors.centerIn: parent
        width: Spec.boxSomeWidth
        height: Spec.boxSomeHeight
        radius: height / 2
        color: root.enabled ? root.look.textInverse : root.look.textDisabled
        visible: root.some
    }
}
