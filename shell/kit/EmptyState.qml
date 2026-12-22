import QtQuick
import qs

// Nothing in a list. Calm when all is well; if something is missing, say what to
// do, with a button only when there is a next step.
Column {
    id: root

    property string text: "simply lovely."
    property string action

    signal acted

    spacing: Livery.spaceControls

    Label {
        anchors.horizontalCenter: parent.horizontalCenter
        font.pixelSize: Spec.emptyText
        color: Livery.textTertiary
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
