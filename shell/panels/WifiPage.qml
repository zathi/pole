import QtQuick
import Quickshell
import Quickshell.Networking as Net
import qs
import qs.kit
import qs.kit as Kit
import qs.config
import qs.services
import qs.panels

// The networks around. It looks for them only while it is open. A password goes
// straight to NetworkManager and is never kept here.
Column {
    id: root

    property string opened: "" // the network with more under it
    property string wrong: "" // the network that did not connect
    property string reason: ""

    signal back

    // one Pole can join: with a password or none
    function simple(network: var): bool {
        return [Net.WifiSecurityType.Open, Net.WifiSecurityType.Owe, Net.WifiSecurityType.Wpa2Psk,
            Net.WifiSecurityType.WpaPsk, Net.WifiSecurityType.Sae].includes(network.security);
    }
    function use(network: var): void {
        wrong = "";
        if (network.connected || (Network.locked(network) && !network.known && simple(network)))
            opened = opened === network.name ? "" : network.name;
        else if (network.known || simple(network))
            Network.join(network, "");
    }
    function look(): void {
        Network.scan(Network.wifiOn);
    }

    spacing: Livery.spaceControls
    Component.onCompleted: {
        look();
        head.take();
    }
    Component.onDestruction: Network.scan(false)

    Connections {
        target: Network
        function onWifiOnChanged(): void { root.look(); }
        function onFailed(network: string, reason: string): void {
            root.wrong = network;
            root.reason = reason;
            // a wrong password is asked for again, in the same place
            if (reason === "password")
                root.opened = network;
        }
    }

    PageHead {
        id: head
        title: "Wi-Fi"
        on: Network.wifiOn
        usable: Network.hasWifi
        onBack: root.back()
        onToggled: on => Network.setWifi(on)
    }
    EmptyState {
        anchors.horizontalCenter: parent.horizontalCenter
        text: Network.hasWifi ? "Wi-Fi is off" : Network.wifiWhy
        visible: !Network.wifiOn
    }
    Row {
        spacing: Livery.spaceIconLabel
        visible: Network.wifiOn && Network.networks.length === 0

        Loading { anchors.verticalCenter: parent.verticalCenter }
        Label {
            type: Livery.typeCaptionPointer
            color: root.parent?.look?.textTertiary ?? Livery.textTertiary
            text: "Looking for networks"
        }
    }
    Rectangle {
        width: parent.width
        height: list.height
        radius: Livery.radiusControlL
        color: Livery.bgGroup
        visible: Network.wifiOn && Network.networks.length > 0

        ScrollArea {
            id: list
            width: parent.width
            height: Math.min(contentHeight, Spec.rest)
            contentHeight: rows.height
            clip: interactive

            Column {
                id: rows
                width: parent.width

                Repeater {
                    model: ScriptModel { values: Network.networks }

                    Place {
                        id: place

                        required property var modelData
                        readonly property bool failed: root.wrong === modelData.name

                        name: !Privacy.hides("networks") ? modelData.name
                            : modelData.connected ? "Your network" : modelData.known ? "A network you know" : "A network"
                        text: failed && root.reason !== "password" ? "Could not connect"
                            : !root.simple(modelData) && !modelData.known ? "Needs a company sign-in" : ""
                        connected: modelData.connected
                        busy: modelData.stateChanging
                        locked: Network.locked(modelData) && !modelData.known
                        level: modelData.signalStrength
                        open: root.opened === modelData.name && !busy
                        onClicked: root.use(modelData)
                        onOpenChanged: if (open) Qt.callLater(() => list.show(place))

                        Row {
                            spacing: Livery.spaceIconLabel
                            visible: place.modelData.connected

                            Button {
                                size: Livery.sizeHeightDense
                                text: "Disconnect"
                                onClicked: {
                                    root.opened = "";
                                    Network.leave(place.modelData);
                                }
                            }
                        }
                        Item {
                            width: parent.width
                            height: visible ? password.implicitHeight : 0
                            visible: !place.modelData.connected

                            function send(): void {
                                if (password.text === "")
                                    return;
                                root.wrong = "";
                                Network.join(place.modelData, password.text);
                                password.text = "";
                            }

                            Field {
                                id: password
                                width: parent.width - join.width - Livery.spaceIconLabel
                                label: "Password"
                                echoMode: TextInput.Password
                                help: place.failed ? "Wrong password, try again" : ""
                                onAccepted: parent.send()
                                onVisibleChanged: if (visible) input.forceActiveFocus()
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
        }
    }
}
