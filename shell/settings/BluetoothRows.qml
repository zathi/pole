import QtQuick
import qs
import qs.kit
import qs.panels as Panels
import qs.services
import qs.settings

// Bluetooth, with the list the quick settings have.
Column {
    id: root

    property string query
    readonly property bool any: query === "" || Pages.has("bluetooth my devices nearby pair forget", query)

    spacing: Spec.gap

    Group {
        width: parent.width

        SettingRow {
            title: "bluetooth"
            text: !Bluetooth.available ? Bluetooth.why : Bluetooth.blocked ? "a switch on this computer turned it off" : ""
            enabled: Bluetooth.available && !Bluetooth.blocked

            Toggle {
                on: Bluetooth.on
                Accessible.name: "bluetooth"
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
