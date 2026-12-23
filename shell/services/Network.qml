pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Networking as Net

// NetworkManager. Passwords go to its own store and are never kept here.
Singleton {
    id: root

    readonly property bool available: Net.Networking.backend === Net.NetworkBackendType.NetworkManager
        && Bus.systemOwner("org.freedesktop.NetworkManager") !== 0
    readonly property string why: available ? "" : "NetworkManager is not running"

    readonly property var devices: available ? Net.Networking.devices.values : []
    readonly property var wired: devices.find(d => d.type === Net.DeviceType.Wired && d.connected) ?? null
    readonly property var wifi: devices.find(d => d.type === Net.DeviceType.Wifi) ?? null

    readonly property bool hasWifi: wifi !== null
    readonly property string wifiWhy: hasWifi ? "" : available ? "This computer has no Wi-Fi" : why
    readonly property bool wifiOn: hasWifi && Net.Networking.wifiEnabled
    // known ones first, then the strongest
    readonly property var networks: wifi ? [...wifi.networks.values].sort((a, b) =>
        b.connected - a.connected || b.known - a.known || b.signalStrength - a.signalStrength) : []
    readonly property var joined: networks.find(n => n.connected) ?? null

    readonly property bool connected: wired !== null || joined !== null
    readonly property bool portal: available && Net.Networking.connectivity === Net.NetworkConnectivity.Portal
    // NetworkManager only knows about the internet when it is set to check
    readonly property bool online: connected && ![Net.NetworkConnectivity.None,
        Net.NetworkConnectivity.Limited, Net.NetworkConnectivity.Portal].includes(Net.Networking.connectivity)

    // never an interface name: "wired", or the name the person gave it
    readonly property string name: {
        if (!wired)
            return joined?.name ?? "";
        const own = wired.network?.name ?? "";
        return own === "" || own === wired.name || /^wired connection \d+$/i.test(own) ? "Wired" : own;
    }

    signal failed(string network, string reason)

    function setWifi(on: bool): void {
        if (hasWifi)
            Net.Networking.wifiEnabled = on;
    }
    // looking for networks costs power: on only while a list is open
    function scan(on: bool): void {
        if (wifi)
            wifi.scannerEnabled = on;
    }
    function locked(network: var): bool {
        return ![Net.WifiSecurityType.Open, Net.WifiSecurityType.Owe].includes(network.security);
    }
    // without a password for a known or an open network
    function join(network: var, password: string): void {
        if (password !== "")
            network.connectWithPsk(password);
        else
            network.connect();
    }
    function leave(network: var): void {
        network.disconnect();
    }
    function forget(network: var): void {
        network.forget();
    }

    Instantiator {
        model: root.networks

        Connections {
            required property var modelData
            target: modelData
            function onConnectionFailed(reason: int): void {
                const wrong = [Net.ConnectionFailReason.NoSecrets, Net.ConnectionFailReason.WifiAuthTimeout];
                root.failed(modelData.name, wrong.includes(reason) ? "password" : "connection");
            }
        }
    }
}
