import QtQuick
import Quickshell
import qs

// A condition or a choice. Banded: the flag with chalk inside it. Empty: small
// and thin, nothing chosen.
Rectangle {
    id: root

    readonly property var look: Look.of(QsWindow.window)

    property color flag: root.look.signalAsk
    property bool banded: false
    property bool empty: false

    implicitWidth: empty ? Spec.ringEmpty : Spec.ring
    implicitHeight: implicitWidth
    radius: height / 2
    color: "transparent"
    border.width: empty ? Spec.ringEmptyLine : banded ? Spec.ringFlagLine : Spec.ringLine
    border.color: empty ? root.look.textDisabled : flag

    Rectangle {
        anchors.fill: parent
        anchors.margins: Spec.ringFlagLine
        radius: height / 2
        color: "transparent"
        border.width: Spec.ringLine
        border.color: root.look.textPrimary
        visible: root.banded && !root.empty
    }
}
