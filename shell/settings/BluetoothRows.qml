import QtQuick
import qs
import qs.kit
import qs.panels as Panels
import qs.services
import qs.settings

// Bluetooth, with the list the quick settings have.
Cards {
    Card {
        at: "top"
        label: "Devices"
        head: Toggle {
            on: Bluetooth.on
            visible: Bluetooth.available && !Bluetooth.blocked
            Accessible.name: "Bluetooth"
            onToggled: on => Bluetooth.set(on)
        }

        SettingRow {
            title: Bluetooth.available ? "Bluetooth is off" : "No Bluetooth"
            text: !Bluetooth.available ? Pages.capital(Bluetooth.why) : Bluetooth.blocked ? "A switch on this computer turned it off" : ""
            enabled: false
            visible: !Bluetooth.on
        }
        Item {
            width: parent?.width ?? 0
            height: list.height + Livery.spaceIconLabel
            visible: Bluetooth.on

            Panels.BluetoothPage {
                id: list
                x: Livery.spacePanel
                width: parent.width - 2 * x
                full: true
            }
        }
    }
}
