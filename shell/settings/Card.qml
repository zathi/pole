import QtQuick
import qs
import qs.kit
import qs.settings

// A notification at the size it takes on the island, at the top of a banner.
Rectangle {
    id: root

    property string from
    property string text
    property real rest: 1

    anchors.horizontalCenter: parent.horizontalCenter
    y: Spec.islandTop
    width: Spec.openWidth
    height: Spec.openHeight
    radius: Spec.openRadius
    color: Dark.bgFloat
    border.width: Spec.line
    border.color: Dark.lineDefault
    opacity: rest
    visible: opacity > 0

    Column {
        anchors.verticalCenter: parent.verticalCenter
        x: Spec.openPadding
        width: parent.width - 2 * x
        spacing: Livery.spaceChip

        Label {
            type: Livery.typeLabelPointer
            font.letterSpacing: 0
            color: Dark.textTertiary
            text: root.from
        }
        Label {
            width: parent.width
            elide: Text.ElideRight
            type: Livery.typeTitlePointer
            color: Dark.textPrimary
            text: root.text
        }
    }
}
