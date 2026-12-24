import QtQuick
import Quickshell.Services.Notifications
import qs
import qs.kit
import qs.island

// A notification: its app's icon, what it says, and who says it. Answering happens in its
// last line.
Item {
    id: root

    property Notification note
    property bool replying: false
    readonly property var said: Notes.said(note)

    signal done

    function send(): void {
        if (field.text.trim() === "")
            return;
        note?.sendInlineReply(field.text);
        done();
    }

    onReplyingChanged: if (replying) field.forceActiveFocus()

    NoteIcon {
        id: icon
        x: Spec.notePadding
        anchors.verticalCenter: parent.verticalCenter
        note: root.note
        ground: Livery.bgFloat
        flag: root.note?.urgency === NotificationUrgency.Critical ? Livery.signalCritical : Livery.signalAsk
    }
    Words {
        id: when
        anchors.right: parent.right
        anchors.rightMargin: Spec.notePadding
        y: lines.y + (title.height - height) / 2
        color: Livery.textTertiary
        text: Notes.when(root.note)
    }
    Column {
        id: lines
        x: icon.x + icon.width + Spec.noteGap
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width - x - Spec.notePadding

        Words {
            id: title
            width: when.x - lines.x - Livery.spaceControls
            elide: Text.ElideRight
            type: Livery.typeTitlePointer
            text: root.said.title
        }
        Item {
            width: parent.width
            height: under.height

            Words {
                id: under
                width: parent.width
                elide: Text.ElideRight
                wrapMode: Text.Wrap
                maximumLineCount: Spec.noteLines
                color: Livery.textSecondary
                text: root.replying ? " " : root.said.under
            }
            TextInput {
                id: field
                width: parent.width - enter.width - Livery.spaceControls
                anchors.verticalCenter: parent.verticalCenter
                clip: true
                color: Livery.textPrimary
                font: hint.font
                selectionColor: Livery.bgInverse
                selectedTextColor: Livery.textInverse
                selectByMouse: true
                cursorDelegate: Caret {}
                visible: root.replying
                Keys.onReturnPressed: root.send()
                Keys.onEnterPressed: root.send()
            }
            Words {
                id: hint
                anchors.verticalCenter: parent.verticalCenter
                color: Livery.textTertiary
                text: root.note?.inlineReplyPlaceholder || "Reply"
                visible: root.replying && field.text === ""
            }
            Keycap {
                id: enter
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                text: "↵"
                visible: root.replying
            }
        }
    }
}
