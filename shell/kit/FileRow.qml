import QtQuick
import qs

// One file on its way in, with its own three sectors.
Item {
    id: root

    property string name
    property string size
    property real progress: 0 // 1 is added
    property string problem

    implicitWidth: Spec.sliderWidth
    implicitHeight: label.implicitHeight

    Label {
        id: label
        width: parent.width - side.width - Livery.spaceControls
        elide: Text.ElideMiddle
        text: root.name
    }
    Row {
        id: side
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        spacing: Spec.fieldGap

        Label {
            type: Livery.typeLabelPointer
            font.letterSpacing: 0
            color: Livery.textTertiary
            text: root.size
            visible: root.progress < 1 && root.problem === ""
        }
        Loading {
            anchors.verticalCenter: parent.verticalCenter
            implicitWidth: Spec.fileProgress
            value: root.progress
            visible: root.progress < 1 && root.problem === ""
        }
        Status {
            flag: root.problem !== "" ? Livery.signalCaution : Livery.signalOk
            text: root.problem || "added"
            visible: root.progress >= 1 || root.problem !== ""
        }
    }
}
