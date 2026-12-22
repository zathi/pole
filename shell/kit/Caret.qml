import QtQuick
import Quickshell
import qs

// Where typing lands.
Rectangle {
    id: root

    readonly property var look: Look.of(QsWindow.window)

    width: Spec.caretWidth
    height: Spec.caretHeight
    color: root.look.signalSelect
    visible: parent?.activeFocus ?? false
}
