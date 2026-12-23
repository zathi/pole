import QtQuick
import qs
import qs.kit
import qs.panels as Panels
import qs.services
import qs.settings

// Bluetooth, with the list the quick settings have.
Column {
    id: root

    spacing: Spec.gap

    Group {
        width: parent.width

        SettingRow {
            title: "Bluetooth"
            text: !Bluetooth.available ? Bluetooth.why : Bluetooth.blocked ? "A switch on this computer turned it off" : ""
            enabled: Bluetooth.available && !Bluetooth.blocked

            Toggle {
                on: Bluetooth.on
                Accessible.name: "Bluetooth"
                onToggled: on => Bluetooth.set(on)
            }
        }
    }
    Panels.BluetoothPage {
        width: parent.width
        full: true
        visible: Bluetooth.on
    }
}
