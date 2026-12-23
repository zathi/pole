import QtQuick
import Quickshell
import Quickshell.Bluetooth as Bluez
import qs.services
import qs.center

// Your devices, then the ones nearby. This computer is seen, and looks around, only
// while the list is open.
List {
    id: root

    function look(): void {
        if (Bluetooth.on)
            Bluetooth.scan(true);
    }

    empty: !Bluetooth.available ? Bluetooth.why : Bluetooth.blocked ? "A switch on this computer turned it off"
        : !Bluetooth.on ? "Bluetooth is off" : Bluetooth.devices.length === 0 ? "Looking for devices" : ""
    action: Bluetooth.available && !Bluetooth.blocked && !Bluetooth.on ? "Turn on" : ""
    looking: Bluetooth.scanning
    onActed: Bluetooth.set(true)
    Component.onCompleted: look()
    Component.onDestruction: if (Bluetooth.on) Bluetooth.scan(false)

    Connections {
        target: Bluetooth
        function onOnChanged(): void { root.look(); }
    }

    Repeater {
        model: ScriptModel { values: [...Bluetooth.mine, ...Bluetooth.nearby] }

        PartRow {
            required property var modelData
            readonly property int battery: Bluetooth.battery(modelData)

            name: modelData.name
            text: battery >= 0 ? `${battery}% left` : modelData.connected ? "Connected" : modelData.paired ? "Paired" : "Nearby"
            chosen: modelData.connected
            say: chosen ? "Disconnect" : "Connect"
            busy: modelData.pairing || [Bluez.BluetoothDeviceState.Connecting,
                Bluez.BluetoothDeviceState.Disconnecting].includes(modelData.state)
            onClicked: modelData.connected ? modelData.disconnect() : modelData.paired ? modelData.connect() : modelData.pair()
        }
    }
}
