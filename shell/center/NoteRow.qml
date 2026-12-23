import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import qs
import qs.kit
import qs.config
import qs.services
import qs.island as Island
import qs.center

// One notification on one line of the panel: its app, what it says and when it came. A
// click does what its app offers; the cross, or Delete, dismisses it.
Control {
    id: root

    property Notification note
    readonly property bool hidden: Privacy.hides("notifications")
    readonly property string said: {
        const title = Island.Notes.plain(note?.summary ?? ""), body = Island.Notes.plain(note?.body ?? "");
        return hidden ? "New notification" : [title, body].filter(t => t).join(": ");
    }
    property real iconSize: Spec.noteIcon
    property bool alarm: false // its app calls it critical, and it says so
    property bool torn: false // on its way out

    signal dismissed // once it is gone
    signal used

    function dismiss(): void {
        if (torn)
            return;
        torn = true;
        film.pull();
        gone.start();
    }

    keys: [Qt.Key_Return, Qt.Key_Enter, Qt.Key_Space]
    interactive: !torn
    activeFocusOnTab: true
    radius: Livery.radiusControlL
    Accessible.role: Accessible.ListItem
    Accessible.name: `${note?.appName}: ${said}`
    Keys.onDeletePressed: dismiss()
    onClicked: {
        const own = Island.Notes.open(note);
        if (!own)
            return;
        own.invoke();
        used();
    }
    // the row may show the next one after it
    onNoteChanged: {
        torn = false;
        film.reset();
    }

    Timer {
        id: gone
        interval: Motion.morph
        onTriggered: {
            root.dismissed();
            if (Notifications.list.includes(root.note))
                root.note.dismiss();
        }
    }

    Item {
        anchors.fill: parent
        opacity: film.remains

        NoteIcon {
            id: icon
            anchors.verticalCenter: parent.verticalCenter
            note: root.note
            size: root.iconSize
        }
        Column {
            anchors.left: icon.right
            anchors.leftMargin: Livery.spaceControls
            anchors.right: when.left
            anchors.rightMargin: Livery.spaceControls
            anchors.verticalCenter: parent.verticalCenter

            Label {
                width: parent.width
                leftPadding: root.alarm ? alarm.width + Livery.spaceIconLabel : 0
                elide: Text.ElideRight
                type: Livery.typeTitlePointer
                text: Island.Notes.plain(root.note?.appName ?? "") || "Notification"

                Point {
                    id: alarm
                    anchors.verticalCenter: parent.verticalCenter
                    flag: Livery.signalCritical
                    visible: root.alarm
                }
            }
            Label {
                width: parent.width
                elide: Text.ElideRight
                color: Livery.textSecondary
                text: root.said
            }
        }
        When {
            id: when
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            opacity: close.shown ? 0 : 1
            text: {
                Agenda.now; // again every minute
                return Island.Notes.when(root.note);
            }
        }
        Round {
            id: close
            readonly property bool shown: root.hovered || hovered || root.ringed
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            size: Livery.sizeHeightDense
            icon: "close"
            name: "Dismiss"
            focusItem: root // Delete does the same
            focused: false
            opacity: shown ? 1 : 0
            onClicked: root.dismiss()
        }
    }
    TearOff {
        id: film
        anchors.fill: parent
        radius: root.radius
    }
}
