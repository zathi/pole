import QtQuick
import qs
import qs.kit
import qs.island as Island
import qs.center

// What Pole itself says, on the same card as a notification: the battery, the disk, a
// reminder, the rain, something that finished, a break.
Item {
    id: root

    property var moment // of island/Moments.qml
    readonly property string kind: moment?.kind ?? ""
    readonly property string key: moment?.key ?? ""
    readonly property bool critical: kind === "critical"
    readonly property string title: kind === "charging" ? "Charging" : kind === "break" ? "Break reminder"
        : key === "battery" ? "Low battery" : critical ? "Disk" : key === "reminder" ? "Reminder" : key === "rain" ? "Rain" : "Done"
    readonly property string value: moment?.what?.value ?? ""

    signal used

    MouseArea {
        anchors.fill: parent
        onClicked: root.used()
    }
    NoteIcon {
        id: icon
        anchors.verticalCenter: parent.verticalCenter
        size: Spec.cardIcon
        glyph: root.kind === "charging" ? "charging" : root.key === "battery" ? "battery" : root.critical ? "folder"
            : root.kind === "break" ? "clock" : root.key === "reminder" ? "calendar" : root.key === "rain" ? "notifications" : "done"
        ink: root.critical ? Livery.signalCritical : Livery.textPrimary
    }
    Column {
        anchors.left: icon.right
        anchors.leftMargin: Livery.spaceControls
        anchors.right: end.left
        anchors.rightMargin: Livery.spaceControls
        anchors.verticalCenter: parent.verticalCenter

        Label {
            width: parent.width
            elide: Text.ElideRight
            type: Livery.typeTitlePointer
            text: root.title
        }
        Label {
            width: parent.width
            elide: Text.ElideRight
            color: Livery.textSecondary
            text: root.kind === "charging" ? `${root.moment.what.percent}%` : root.moment?.what?.text ?? ""
            visible: text !== ""
        }
    }
    Row {
        id: end
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter

        When {
            text: root.value
            visible: text !== ""
        }
        Button {
            size: Livery.sizeHeightDense
            text: "Later"
            visible: root.kind === "break"
            onClicked: Island.News.later()
        }
    }
}
