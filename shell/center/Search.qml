import QtQuick
import qs
import qs.kit
import qs.mod
import qs.center

// The top of the panel. The first letter opens the launcher with it.
Item {
    id: root

    property alias name: field.name // of the panel, in Shared
    property alias field: field
    property bool served: false // the keys come from another window: see mod/TypeAhead.qml
    onServedChanged: caret()
    Component.onCompleted: caret()
    function caret(): void {
        field.cursorVisible = served || field.activeFocus; // Qt makes the caret with the focus
    }

    Icon {
        id: glyph
        x: Spec.searchPadding
        anchors.verticalCenter: parent.verticalCenter
        name: "search"
        size: Spec.levelIconWide
        color: Livery.textBody
    }
    TypeAhead {
        id: field
        anchors.left: glyph.right
        anchors.leftMargin: Spec.searchGap
        anchors.right: parent.right
        anchors.rightMargin: Spec.searchPadding
        anchors.verticalCenter: parent.verticalCenter
        activeFocusOnTab: true
        clip: true
        color: Livery.textPrimary
        font.family: Livery.typeBodyPointer.family
        font.pixelSize: Spec.searchText
        // as tall as the line, or it would hang from its top
        cursorDelegate: Caret { height: field.height; visible: field.activeFocus || root.served }
        Accessible.name: hint.text
        // the ring shows from the first Tab
        Keys.onTabPressed: event => { Modality.keys = true; event.accepted = false; }
        Keys.onBacktabPressed: event => { Modality.keys = true; event.accepted = false; }

        Label {
            id: hint
            x: Spec.searchCaret
            anchors.verticalCenter: parent.verticalCenter
            font.pixelSize: Spec.searchText
            color: Livery.textSecondary
            text: "Type to search"
            visible: field.text === ""
        }
    }
}
