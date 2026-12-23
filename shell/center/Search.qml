import QtQuick
import qs
import qs.kit
import qs.center

// The top of the panel. The first letter opens the launcher with it.
Item {
    id: root

    Icon {
        id: glyph
        x: Spec.searchPadding
        anchors.verticalCenter: parent.verticalCenter
        name: "search"
        size: Spec.levelIconWide
        color: Livery.textBody
    }
    TextInput {
        id: field
        anchors.left: glyph.right
        anchors.leftMargin: Spec.searchGap
        anchors.right: parent.right
        anchors.rightMargin: Spec.searchPadding
        anchors.verticalCenter: parent.verticalCenter
        focus: true
        activeFocusOnTab: true
        clip: true
        color: Livery.textPrimary
        font.family: Livery.typeBodyPointer.family
        font.pixelSize: Spec.searchText
        cursorDelegate: Caret {}
        Accessible.name: hint.text

        Label {
            id: hint
            anchors.verticalCenter: parent.verticalCenter
            font.pixelSize: Spec.searchText
            color: Livery.textSecondary
            text: "Type to search"
            visible: field.text === ""
        }
    }
}
