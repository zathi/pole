import QtQuick
import Quickshell
import qs

Item {
    id: root

    readonly property var look: Look.of(QsWindow.window)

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
            color: root.look.textBody
            text: root.text
        }
        Keycap {
            anchors.verticalCenter: parent.verticalCenter
            text: root.key
            visible: text !== ""
        }
    }
}
