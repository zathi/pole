import QtQuick
import Quickshell
import qs
import qs.kit
import qs.services
import qs.center

// The notifications: three to a square, and more by scrolling; in a low tile, the two
// newest side by side.
Tile {
    id: root

    readonly property bool strip: width > 2 * height
    readonly property list<var> notes: [...Notifications.list].sort((a, b) =>
        (Notifications.times[b.id] ?? 0) - (Notifications.times[a.id] ?? 0) || b.id - a.id)

    signal used

    Label {
        x: Spec.padding
        y: Spec.padding
        type: Livery.typeSectionPointer
        text: "Notifications"
        visible: !root.strip
    }
    Label {
        anchors.right: parent.right
        anchors.rightMargin: Spec.padding
        y: Spec.padding
        type: Livery.typeCaptionTouch
        color: Livery.textSecondary
        text: root.notes.length
        visible: !root.strip && root.notes.length > 0
    }
    EmptyState {
        anchors.centerIn: parent
        text: Notifications.available ? "Simply lovely." : Notifications.why
        visible: root.notes.length === 0
    }

    NoteList {
        x: Spec.padding
        y: Spec.padding + Livery.spaceGroup + Livery.spaceControls
        width: parent.width - 2 * x
        height: parent.height - y - Spec.noteBottom
        row: height / Spec.noteRows
        notes: root.notes
        visible: !root.strip && root.notes.length > 0
        onUsed: root.used()
    }
    Row {
        x: Spec.noteStripLeft
        width: parent.width - x - Spec.padding
        height: parent.height
        spacing: Spec.noteStripGap
        visible: root.strip

        Repeater {
            model: ScriptModel { values: root.strip ? root.notes.slice(0, Spec.noteStrip) : [] }

            NoteRow {
                required property var modelData
                anchors.verticalCenter: parent.verticalCenter
                width: (parent.width - Spec.noteStripGap) / Spec.noteStrip
                height: Spec.partRow
                note: modelData
                onUsed: root.used()
            }
        }
    }
}
