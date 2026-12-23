import QtQuick
import Quickshell.Services.Notifications
import qs
import qs.kit
import qs.config
import qs.island

// A notification: who, what, and what a click does. Answering happens in its
// last line.
Item {
    id: root

    property Notification note
    property bool replying: false
    readonly property string answers: Notes.answers(note)
    readonly property bool hidden: Privacy.hides("notifications")
    readonly property string title: hidden ? "new notification" : Notes.plain(note?.summary ?? "")
    readonly property string body: hidden ? "" : Notes.plain(note?.body ?? "")

    signal done

    function send(): void {
        if (field.text.trim() === "")
            return;
        note?.sendInlineReply(field.text);
        done();
    }

    onReplyingChanged: if (replying) field.forceActiveFocus()

    Row {
        x: Spec.notePadding
        y: Spec.noteHead
        spacing: Livery.spaceIconLabel

        Point {
            anchors.verticalCenter: parent.verticalCenter
            implicitWidth: Spec.notePoint
            implicitHeight: Spec.notePoint
            flag: root.note?.urgency === NotificationUrgency.Critical ? Livery.signalCritical : Livery.signalAsk
        }
        Mono {
            width: Math.min(implicitWidth, root.width - 2 * Spec.notePadding - parent.spacing - Spec.notePoint
                - when.width - Livery.spaceControls)
            elide: Text.ElideRight
            text: root.note?.appName ?? ""
        }
    }
    Mono {
        id: when
        anchors.right: parent.right
        anchors.rightMargin: Spec.notePadding
        y: Spec.noteHead
        text: Notes.when(root.note)
    }
    Words {
        x: Spec.notePadding
        y: Spec.noteTitle
        width: parent.width - 2 * Spec.notePadding
        elide: Text.ElideRight
        type: Livery.typeTitlePointer
        text: root.title === "" ? root.body
            : root.answers !== "" && root.body !== "" ? `${root.title}: ${root.body}` : root.title
    }
    Words {
        x: Spec.notePadding
        y: Spec.noteHint
        width: parent.width - 2 * Spec.notePadding
        elide: Text.ElideRight
        type: Livery.typeCaptionPointer
        color: Livery.textTertiary
        visible: !root.replying
        text: root.answers === "reply" ? "click to reply" : root.answers === "open" ? "click to open"
            : root.title === "" ? "" : root.body
    }

    Item {
        x: Spec.notePadding
        y: Spec.noteHint
        width: parent.width - 2 * Spec.notePadding
        height: hint.height
        visible: root.replying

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
            Keys.onReturnPressed: root.send()
            Keys.onEnterPressed: root.send()
        }
        Words {
            id: hint
            anchors.verticalCenter: parent.verticalCenter
            type: Livery.typeCaptionPointer
            color: Livery.textTertiary
            text: root.note?.inlineReplyPlaceholder || "reply"
            opacity: field.text === "" ? 1 : 0
        }
        Keycap {
            id: enter
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            text: "↵"
        }
    }
}
