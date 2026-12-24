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
    property real room: parent?.width ?? 0 // it wraps in this, and is smaller where that is narrow

    signal acted

    spacing: Livery.spaceControls

    Label {
        anchors.horizontalCenter: parent.horizontalCenter
        width: Math.min(implicitWidth, root.room)
        type: root.room < Spec.emptyNarrow ? Livery.typeSectionPointer : Livery.typeDisplaySPointer
        color: root.look.textSecondary
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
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
