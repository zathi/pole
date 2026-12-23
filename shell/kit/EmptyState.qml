import QtQuick
import Quickshell
import qs

// Nothing in a list. Calm when all is well; if something is missing, say what to
// do, with a button only when there is a next step.
Column {
    id: root

    readonly property var look: Look.of(QsWindow.window)

    property string text: "Simply lovely."
    property string action

    signal acted

    spacing: Livery.spaceControls

    Label {
        anchors.horizontalCenter: parent.horizontalCenter
        font.pixelSize: Spec.emptyText * grow
        color: root.look.textTertiary
        text: root.text
    }
    Button {
        anchors.horizontalCenter: parent.horizontalCenter
        size: Livery.sizeHeightDense
        text: root.action
        visible: text !== ""
        onClicked: root.acted()
    }
}
