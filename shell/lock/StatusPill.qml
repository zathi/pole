import QtQuick
import Quickshell
import qs
import qs.kit
import qs.services
import qs.lock

// How the machine is, only when it has something to say, and the power menu.
LockPill {
    id: root

    readonly property alias menuOpen: menu.opened

    property bool keyboard: false // which layout types the password

    signal closed

    Row {
        anchors.verticalCenter: parent.verticalCenter
        spacing: Livery.spaceIconLabel
        visible: Network.available && !Network.connected

        Point {
            anchors.verticalCenter: parent.verticalCenter
            flag: Look.lock.signalCaution
        }
        Label {
            type: Livery.typeLabelPointer
            color: Look.lock.textSecondary
            text: "offline"
        }
    }
    Row {
        anchors.verticalCenter: parent.verticalCenter
        spacing: Livery.spaceIconLabel
        visible: Power.available

        Sectors {
            anchors.verticalCenter: parent.verticalCenter
            width: Spec.batteryWidth
            height: Spec.batteryHeight
            value: Power.percent / 100
        }
        Label {
            type: Livery.typeLabelPointer
            color: Look.lock.textSecondary
            text: Power.percent + "%"
        }
    }
    Label {
        anchors.verticalCenter: parent.verticalCenter
        visible: root.keyboard && text !== ""
        type: Livery.typeLabelPointer
        color: Look.lock.textSecondary
        text: (Niri.layouts[Niri.layout] ?? "").toLowerCase()
    }
    Button {
        id: button
        size: Livery.sizeHeightDense
        icon: "power"
        tip: "power"
        open: menu.opened
        onClicked: menu.opened ? menu.close() : menu.open()

        Popover {
            id: menu
            parent: root
            alignRight: true
            padding: Spec.submitInset
            onOpened: sleep.forceActiveFocus()
            onClosed: root.closed()

            contentItem: Column {
                spacing: Livery.spaceIconLabel

                Entry {
                    id: sleep
                    width: Spec.menuWidth
                    text: "sleep"
                    KeyNavigation.down: restart
                    onClicked: {
                        menu.close();
                        Quickshell.execDetached(["systemctl", "suspend"]);
                    }
                }
                HoldButton {
                    id: restart
                    width: Spec.menuWidth
                    text: "restart"
                    KeyNavigation.down: off
                    onConfirmed: Quickshell.execDetached(["systemctl", "reboot"])
                }
                HoldButton {
                    id: off
                    width: Spec.menuWidth
                    text: "shut down"
                    onConfirmed: Quickshell.execDetached(["systemctl", "poweroff"])
                }
            }
        }
    }
}
