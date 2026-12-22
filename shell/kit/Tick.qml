import QtQuick
import QtQuick.Shapes
import qs

// The square of a checkbox: empty, ticked, or some of what it stands for.
Rectangle {
    id: root

    property bool on: false
    property bool some: false
    property bool error: false
    property color rest: Livery.bgControl
    readonly property bool lit: enabled && (on || some)

    implicitWidth: Spec.box
    implicitHeight: implicitWidth
    radius: Spec.boxRadius
    color: lit ? Livery.bgInverse : enabled ? rest : Livery.bgGroup
    border.width: lit ? 0 : Spec.line
    border.color: error ? Livery.signalCaution : enabled ? Livery.lineDefault : Livery.bgHover

    Shape {
        anchors.centerIn: parent
        width: Spec.boxTick
        height: Spec.boxTick
        visible: root.on && !root.some
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: root.enabled ? Livery.textInverse : Livery.textDisabled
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
        color: root.enabled ? Livery.textInverse : Livery.textDisabled
        visible: root.some
    }
}
