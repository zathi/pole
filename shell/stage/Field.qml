import QtQuick
import Quickshell
import qs
import qs.kit
import qs.mod
import qs.center

// The one field of the stage, in its own tile: it stays while the panel turns into the
// launcher.
Tile {
    id: root

    property alias name: field.name // of the panel, in Shared
    property alias stays: field.stays
    property alias field: field
    property string hint
    property bool busy: false
    property bool served: false // the keys come from another window: see mod/TypeAhead.qml
    property Item first // hears the keys before the field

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
        anchors.right: looking.left
        anchors.rightMargin: looking.visible ? Livery.spaceControls : 0
        anchors.verticalCenter: parent.verticalCenter
        activeFocusOnTab: true
        clip: true
        selectByMouse: true
        color: Livery.textPrimary
        selectionColor: Livery.lineDefault
        selectedTextColor: Livery.textPrimary
        font.family: Livery.typeBodyPointer.family
        // the panel's text has its size, but what you type is yours to read
        font.pixelSize: Spec.searchText * TextSize.scale
        // as tall as the line, or it would hang from its top
        cursorDelegate: Caret { height: field.height; visible: field.activeFocus || root.served }
        Accessible.name: root.hint
        Keys.forwardTo: root.first ? [root.first] : Shared.heir && !stays ? [Shared.heir] : []
        // the ring shows from the first Tab
        Keys.onTabPressed: event => { Modality.keys = true; event.accepted = false; }
        Keys.onBacktabPressed: event => { Modality.keys = true; event.accepted = false; }

        Label {
            x: Spec.searchCaret
            anchors.verticalCenter: parent.verticalCenter
            font.pixelSize: field.font.pixelSize
            color: Livery.textSecondary
            text: root.hint
            visible: field.text === ""
        }
    }
    Loading {
        id: looking
        anchors.right: parent.right
        anchors.rightMargin: Spec.searchPadding
        anchors.verticalCenter: parent.verticalCenter
        width: visible ? implicitWidth : 0
        visible: root.busy
    }
}
