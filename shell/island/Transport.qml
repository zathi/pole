import QtQuick
import qs
import qs.kit
import qs.island

// A player's button: a glyph, and a ground only under the pointer or when it is given one.
Control {
    id: root

    property string glyph
    property string name
    property var colours: Livery // Dark on a cover
    property bool lit: true
    property bool dot: false // on, said without colour
    property real side: Spec.transport
    property real iconSize: Spec.transportIcon
    property color ground: "transparent"
    property color over: colours.bgHover

    readonly property color ink: !enabled ? colours.textDisabled : lit ? colours.textPrimary : colours.textSecondary

    implicitWidth: side
    implicitHeight: side
    Accessible.role: Accessible.Button
    Accessible.name: name

    Rectangle {
        anchors.fill: parent
        radius: root.radius
        color: root.enabled && root.hovered && !root.held ? root.over : root.ground
    }
    Icon {
        anchors.centerIn: parent
        name: root.glyph
        size: root.iconSize
        color: root.ink
    }
    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        width: Spec.transportDot
        height: width
        radius: width / 2
        color: root.ink
        visible: root.dot
    }
}
