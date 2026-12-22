import QtQuick
import qs

Item {
    id: root

    property string text
    property string key

    implicitWidth: row.implicitWidth + 2 * Spec.tooltipPadding
    implicitHeight: Livery.sizeHeightDense

    Row {
        id: row
        anchors.centerIn: parent
        spacing: Livery.spaceIconLabel

        Label {
            anchors.verticalCenter: parent.verticalCenter
            type: Livery.typeCaptionPointer
            color: Livery.textBody
            text: root.text
        }
        Keycap {
            anchors.verticalCenter: parent.verticalCenter
            text: root.key
            visible: text !== ""
        }
    }
}
