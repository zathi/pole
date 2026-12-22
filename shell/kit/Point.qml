import QtQuick
import Quickshell
import qs

// Something is on: here, live, new, changed. It switches, it never fades.
Rectangle {
    id: root

    readonly property var look: Look.of(QsWindow.window)

    property bool on: true
    property color flag: root.look.textPrimary

    implicitWidth: Spec.point
    implicitHeight: Spec.point
    radius: height / 2
    color: on ? flag : root.look.lineDefault
}
