import QtQuick
import qs
import qs.kit
import qs.kit as Kit
import qs.center

// A round button with a glyph. On, it is chalk.
Control {
    id: root

    property string icon
    property string name
    property string tip
    property bool on: false
    property bool bare: false // no ground of its own
    property real size: Spec.arrow
    property real iconSize: Kit.Spec.icon
    property color ground: bare ? "transparent" : on ? Livery.bgInverse : Kit.Spec.lit ? Livery.lineDefault : Livery.bgHover
    property color over: on ? Livery.textBody : bare || Kit.Spec.lit ? Livery.bgHover : Livery.lineDefault
    property color ink: !enabled ? Livery.textDisabled : on ? Livery.textInverse : Livery.textBody

    implicitWidth: size
    implicitHeight: size
    radius: size / 2
    Accessible.role: Accessible.Button
    Accessible.name: name

    Rectangle {
        anchors.fill: parent
        radius: root.radius
        color: root.hovered && !root.held ? root.over : root.ground
    }
    Icon {
        anchors.centerIn: parent
        name: root.icon
        size: root.iconSize
        color: root.ink
    }
    Tooltip {
        text: root.tip
        wanted: root.hovered || root.ringed
    }
}
