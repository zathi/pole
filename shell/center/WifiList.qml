import QtQuick
import Quickshell
import Quickshell.Networking as Net
import qs
import qs.config
import qs.kit
import qs.services
import qs.center

// The networks around. It looks for them only while it is open. A password goes straight
// to NetworkManager and is never kept here.
List {
    id: root

    property string opened: "" // the one that asks for its password
    property string wrong: "" // the one that did not connect
    property string reason: ""

    // one Pole can join: with a password or none
    function simple(network: var): bool {
        return [Net.WifiSecurityType.Open, Net.WifiSecurityType.Owe, Net.WifiSecurityType.Wpa2Psk,
            Net.WifiSecurityType.WpaPsk, Net.WifiSecurityType.Sae].includes(network.security);
    }
    function use(network: var): void {
        wrong = "";
        if (network.known || !Network.locked(network)) {
            opened = "";
            Network.join(network, "");
        } else {
            opened = opened === network.name ? "" : network.name;
        }
    }

    empty: !Network.hasWifi ? Network.wifiWhy : !Network.wifiOn ? "Wi-Fi is off"
        : Network.networks.length === 0 ? "Looking for networks" : ""
    action: Network.hasWifi && !Network.wifiOn ? "Turn on" : ""
    looking: Network.wifiOn && Network.networks.length === 0
    onActed: Network.setWifi(true)
    Component.onCompleted: Network.scan(Network.wifiOn)
    Component.onDestruction: Network.scan(false)

    Connections {
        target: Network
        function onWifiOnChanged(): void { Network.scan(Network.wifiOn); }
        function onFailed(network: string, reason: string): void {
            root.wrong = network;
            root.reason = reason;
            // a wrong password is asked for again, in the same place
            if (reason === "password")
                root.opened = network;
        }
    }

    Repeater {
        model: ScriptModel { values: Network.networks }

        PartRow {
            id: row

            required property var modelData
            readonly property bool failed: root.wrong === modelData.name
            readonly property bool able: modelData.known || root.simple(modelData)

            name: !Privacy.hides("networks") ? modelData.name
                : modelData.connected ? "Your network" : modelData.known ? "A network you know" : "A network"
            text: failed && root.reason !== "password" ? "Could not connect" : !able ? "Needs a company sign-in"
                : Network.locked(modelData) ? "With a password" : "Open"
            chosen: modelData.connected
            say: chosen ? "In use" : able ? "Connect" : ""
            busy: modelData.stateChanging
            still: chosen || !able
            open: root.opened === modelData.name && !busy && !chosen
            onClicked: root.use(modelData)
            onOpenChanged: if (open) Qt.callLater(() => { password.input.forceActiveFocus(); row.parent?.reached(row); })

            Item {
                width: parent.width
                height: password.implicitHeight

                function send(): void {
                    if (password.text === "")
                        return;
                    root.wrong = "";
                    Network.join(row.modelData, password.text);
                    password.text = "";
                }

                Field {
                    id: password
                    width: parent.width - join.width - Livery.spaceIconLabel
                    label: "Password"
                    echoMode: TextInput.Password
                    help: row.failed ? "Wrong password, try again" : ""
                    onAccepted: parent.send()
                }
                Button {
                    id: join
                    anchors.right: parent.right
                    readonly property Item box: password.input.parent
                    y: box.y + (box.height - height) / 2
                    kind: "primary"
                    text: "Connect"
                    onClicked: parent.send()
                }
            }
        }
    }
}
