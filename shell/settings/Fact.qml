import QtQuick
import qs
import qs.kit
import qs.settings

// Something that is so, and is not a setting.
Item {
    id: root

    property string title
    property string value

    width: parent?.width ?? 0
    height: Spec.factRow

    Label {
        id: name
        x: Livery.spacePanel
        anchors.verticalCenter: parent.verticalCenter
        color: Pages.found === root.title ? Livery.textPrimary : Livery.textSecondary
        text: root.title
    }
    Label {
        anchors.left: name.right
        anchors.leftMargin: Livery.spacePanel
        anchors.right: parent.right
        anchors.rightMargin: Livery.spacePanel
        anchors.verticalCenter: parent.verticalCenter
        horizontalAlignment: Text.AlignRight
        elide: Text.ElideRight
        type: Livery.typeLabelPointer
        font.pixelSize: Livery.typeCaptionPointer.size * grow
        font.letterSpacing: 0
        color: Livery.textPrimary
        text: root.value
    }
}
