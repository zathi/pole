pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Bluetooth as Bluez

// The first Bluetooth adapter and its devices.
Singleton {
    id: root

    readonly property bool available: adapter !== null
    readonly property bool bluez: Bus.systemOwner("org.bluez") !== 0
    readonly property string why: available ? "" : bluez ? "This computer has no Bluetooth" : "Bluetooth is not running"

    readonly property var adapter: bluez ? Bluez.Bluetooth.defaultAdapter : null
    readonly property bool on: adapter?.enabled ?? false
    readonly property bool blocked: adapter?.state === Bluez.BluetoothAdapterState.Blocked
    readonly property bool scanning: adapter?.discovering ?? false

    readonly property var devices: adapter ? [...adapter.devices.values].sort((a, b) =>
        b.connected - a.connected || a.name.localeCompare(b.name)) : []
    readonly property var mine: devices.filter(d => d.paired)
    readonly property var nearby: devices.filter(d => !d.paired)

    // the battery of a device in percent, or -1
    function battery(device: var): int {
        return device.batteryAvailable ? Math.round(device.battery * 100) : -1;
    }
    function set(on: bool): void {
        if (adapter)
            adapter.enabled = on;
    }
    // seen and looking only while its page is open
    function scan(on: bool): void {
        if (!adapter)
            return;
        adapter.discoverable = on;
        adapter.discovering = on;
    }
}
