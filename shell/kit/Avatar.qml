import QtQuick
import Quickshell
import qs

// Who. Two initials on carbon, never a colour per person. With no name it is a
// neutral outline. The point is only for where presence matters.
Rectangle {
    id: root

    readonly property var look: Look.of(QsWindow.window)

    property string initials
    property int step: 1 // 24, 32 or 44
    property bool present: false
    property bool cut: false // in a stack
    property bool mono: false
    property bool hovered: false
    property color ground: root.look.bgPanel

    implicitWidth: Spec.avatarSizes[step]
    implicitHeight: implicitWidth
    radius: height / 2
    color: initials === "" ? "transparent" : hovered ? root.look.bgHover : root.look.bgControl
    border.width: cut ? 0 : Spec.line
    border.color: initials === "" ? root.look.textDisabled : root.look.lineDefault

    Rectangle {
        anchors.fill: parent
        anchors.margins: -Spec.cutout
        z: -1
        radius: height / 2
        color: root.ground
        visible: root.cut
    }
    Label {
        anchors.centerIn: parent
        type: root.mono ? Livery.typeLabelPointer : Livery.typeCaptionPointer
        font.pixelSize: root.mono ? type.size : Spec.avatarText[root.step]
        font.weight: Spec.partWeight
        font.letterSpacing: 0
        color: root.mono ? root.look.textSecondary : root.look.textPrimary
        text: root.initials
    }
    Rectangle {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: -Spec.line - Spec.cutout
        width: Spec.presence + 2 * Spec.cutout
        height: width
        radius: height / 2
        color: root.ground
        visible: root.present

        Rectangle {
            anchors.centerIn: parent
            width: Spec.presence
            height: width
            radius: height / 2
            color: root.look.signalOk
        }
    }
}
