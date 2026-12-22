import QtQuick
import QtQuick.Effects
import Quickshell
import qs

// A flag on whoever owns the state, one at a time. Put it before the opaque
// surface it surrounds, with the same geometry.
Item {
    id: root

    readonly property var look: Look.of(QsWindow.window)

    property color flag: root.look.signalAsk
    property real radius: height / 2
    property bool on: true

    opacity: on ? 1 : 0

    Behavior on opacity {
        NumberAnimation { duration: Motion.ms(Spec.rimFade) }
    }

    RectangularShadow {
        anchors.fill: parent
        blur: Spec.rimGlow
        radius: root.radius
        color: Qt.alpha(root.flag, Spec.rimGlowOpacity)
    }

    Rectangle {
        anchors.fill: parent
        anchors.margins: -Spec.line
        radius: root.radius + Spec.line
        color: "transparent"
        border.width: Spec.line
        border.color: Qt.alpha(root.flag, Spec.rimOpacity)
    }
}
