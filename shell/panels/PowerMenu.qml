import QtQuick
import Quickshell
import qs
import qs.kit
import qs.panels

// Lock and sleep at once; restart and shut down only when held.
Panel {
    id: root

    function run(command: list<string>): void {
        Shared.hide("power");
        Quickshell.execDetached(command);
    }

    edge: Qt.TopEdge
    width: Spec.width
    height: grid.height + 2 * Livery.spacePanel
    onOpenChanged: if (open) lock.forceActiveFocus()
    Keys.onEscapePressed: Shared.hide("power")

    MouseArea { anchors.fill: parent } // clicks on it stay on it

    Grid {
        id: grid
        readonly property real cell: (width - spacing) / 2
        x: Livery.spacePanel
        y: Livery.spacePanel
        width: parent.width - 2 * x
        columns: 2
        spacing: Livery.spaceIconLabel

        Button {
            id: lock
            width: grid.cell
            height: Livery.sizeHeightTouch
            text: "lock"
            KeyNavigation.right: sleep
            KeyNavigation.down: restart
            // its own IPC, until Shared has a way to ask for it
            onClicked: root.run(["quickshell", "ipc", "--pid", String(Quickshell.processId), "call", "lock", "run"])
        }
        Button {
            id: sleep
            width: grid.cell
            height: Livery.sizeHeightTouch
            text: "sleep"
            KeyNavigation.left: lock
            KeyNavigation.down: off
            onClicked: root.run(["systemctl", "suspend"])
        }
        HoldButton {
            id: restart
            width: grid.cell
            height: Livery.sizeHeightTouch
            text: "restart"
            KeyNavigation.right: off
            KeyNavigation.up: lock
            onConfirmed: root.run(["systemctl", "reboot"])
        }
        HoldButton {
            id: off
            width: grid.cell
            height: Livery.sizeHeightTouch
            text: "shut down"
            KeyNavigation.left: restart
            KeyNavigation.up: sleep
            onConfirmed: root.run(["systemctl", "poweroff"])
        }
    }
}
