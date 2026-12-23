import QtQuick
import Quickshell
import qs
import qs.kit
import qs.center

// Notifications one under the other. It scrolls when there are more than fit.
Item {
    id: root

    property var notes: []
    property real row: Spec.partRow
    readonly property real reach: Livery.spaceIconLabel // room for the focus ring, which is outside a row

    signal used

    ScrollArea {
        id: scroll
        anchors.fill: parent
        anchors.margins: -root.reach
        contentHeight: column.height + 2 * root.reach
        clip: interactive

        Column {
            id: column
            x: root.reach
            y: root.reach
            width: root.width

            Repeater {
                model: ScriptModel { values: root.notes }

                NoteRow {
                    id: note
                    required property var modelData
                    width: column.width
                    height: root.row
                    note: modelData
                    onUsed: root.used()
                    onActiveFocusChanged: if (activeFocus) scroll.show(around)
                    // the next one takes the keyboard, or the one before it
                    onDismissed: if (activeFocus) nextItemInFocusChain(true).forceActiveFocus()

                    Item { // the row and its ring
                        id: around
                        anchors.fill: parent
                        anchors.margins: -root.reach
                    }
                }
            }
        }
    }
}
