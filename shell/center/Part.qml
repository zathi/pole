import QtQuick
import Quickshell
import qs
import qs.kit
import qs.services
import qs.center

// A list that opens over other tiles: where the sound comes out, the networks, the
// Bluetooth devices, the notifications.
Tile {
    id: root

    property string page
    readonly property var titles: ({ "sound": "Sound", "wi-fi": "Wi-Fi", "bluetooth": "Bluetooth", "notifications": "Notifications" })

    signal back
    signal used

    function take(): void {
        close.forceActiveFocus();
    }
    onPageChanged: if (visible) rise()

    Label {
        x: Spec.partPadding + Livery.spacePanel
        y: Spec.partPadding + (Spec.partHead - height) / 2
        type: Livery.typeSectionPointer
        text: root.titles[root.page] ?? ""
    }
    Round {
        id: close
        anchors.right: parent.right
        anchors.rightMargin: Spec.partPadding + Spec.partGap
        y: Spec.partPadding + (Spec.partHead - height) / 2
        size: Spec.partClose
        icon: "close"
        name: "Back"
        tip: "Back"
        ink: Livery.textPrimary
        onClicked: root.back()
    }
    Loader {
        id: list
        x: Spec.partPadding
        y: Spec.partPadding + Spec.partHead + Spec.partTop
        width: parent.width - 2 * x
        height: parent.height - y - Spec.partPadding
        active: root.visible
        sourceComponent: ({ "sound": sound, "wi-fi": wifi, "bluetooth": bluetooth, "notifications": notes })[root.page] ?? null
    }

    Component { id: sound; SoundList {} }
    Component { id: wifi; WifiList {} }
    Component { id: bluetooth; BluetoothList {} }
    Component {
        id: notes

        Item {
            readonly property var all: [...Notifications.list].sort((a, b) =>
                (Notifications.times[b.id] ?? 0) - (Notifications.times[a.id] ?? 0) || b.id - a.id)

            EmptyState {
                anchors.centerIn: parent
                text: Notifications.available ? "Simply lovely." : Notifications.why
                visible: parent.all.length === 0
            }
            NoteList {
                x: Livery.spacePanel
                width: parent.width - 2 * x
                height: parent.height
                notes: parent.all
                onUsed: root.used()
            }
        }
    }
}
