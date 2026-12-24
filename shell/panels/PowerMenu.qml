import QtQuick
import Quickshell
import qs
import qs.kit
import qs.panels

// Lock and sleep at once; restart and shut down only when held.
Sheet {
    id: root

    function run(command: list<string>): void {
        Shared.hide("power");
        Quickshell.execDetached(command);
    }

    edge: Qt.TopEdge
    width: Spec.width
    height: grid.height
    onOpenChanged: if (open) lock.forceActiveFocus()
    Keys.onEscapePressed: Shared.hide("power")

    Grid {
        id: grid
        readonly property real cell: (width - spacing) / 2
        width: parent.width
        columns: 2
        spacing: Spec.gap

        Now {
            id: lock
            icon: "lock"
            name: "Lock"
            KeyNavigation.right: sleep
            KeyNavigation.down: restart
            onClicked: {
                Shared.hide("power");
                Shared.lockNow();
            }
        }
        Now {
            id: sleep
            icon: "nightLight"
            name: "Sleep"
            KeyNavigation.left: lock
            KeyNavigation.down: off
            onClicked: root.run(["systemctl", "suspend"])
        }
        Held {
            id: restart
            icon: "restart"
            text: "Restart"
            KeyNavigation.right: off
            KeyNavigation.up: lock
            onConfirmed: root.run(["systemctl", "reboot"])
        }
        Held {
            id: off
            icon: "power"
            text: "Shut down"
            KeyNavigation.left: restart
            KeyNavigation.up: sleep
            onConfirmed: root.run(["systemctl", "poweroff"])
        }
    }

    component Now: Control {
        id: now
        property string icon
        property string name

        width: grid.cell
        height: Spec.powerTile
        radius: Livery.radiusCard
        Accessible.role: Accessible.Button
        Accessible.name: name

        PowerFace {
            on: now
            icon: now.icon
            name: now.name
        }
    }
    component Held: Hold {
        id: held
        property string icon

        width: grid.cell
        height: Spec.powerTile
        radius: Livery.radiusCard

        PowerFace {
            on: held
            icon: held.icon
            name: held.says
            danger: true
            armed: held.armed
            progress: held.progress
        }
    }
}
