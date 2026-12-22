import QtQuick
import qs
import qs.kit
import qs.island

// A player's button: play is chalk, the others sit on the group ground.
Control {
    id: root

    property string glyph
    property string name
    property bool primary: false
    property bool quiet: false // no ground of its own
    property bool lit: true // shuffle is on
    property real side: Spec.transport

    readonly property color ink: !enabled ? Dark.textDisabled
        : primary ? Dark.buttonPrimaryText : lit ? Dark.textPrimary : Dark.textTertiary

    implicitWidth: side
    implicitHeight: side
    Accessible.role: Accessible.Button
    Accessible.name: name

    Rectangle {
        anchors.fill: parent
        radius: root.radius
        color: root.primary && root.enabled ? (root.hovered || root.held ? Dark.textBody : Dark.buttonPrimaryBg)
            : root.hovered && !root.held ? Dark.bgHover : root.quiet ? "transparent" : Dark.bgGroup
    }
    Icon {
        anchors.centerIn: parent
        name: root.glyph
        color: root.ink
    }
}
