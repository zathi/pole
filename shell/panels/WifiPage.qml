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

    property bool full: false // in Settings: no head, as tall as it needs, and what is known can be forgotten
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
        if (network.connected || (full && network.known) || (Network.locked(network) && !network.known && simple(network)))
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
        if (!full)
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
        title: "wi-fi"
        visible: !root.full
        on: Network.wifiOn
        usable: Network.hasWifi
        onBack: root.back()
        onToggled: on => Network.setWifi(on)
    }
    EmptyState {
        anchors.horizontalCenter: parent.horizontalCenter
        text: Network.hasWifi ? "wi-fi is off" : Network.wifiWhy
        visible: !Network.wifiOn
    }
    Row {
        spacing: Livery.spaceIconLabel
        visible: Network.wifiOn && Network.networks.length === 0

        Loading { anchors.verticalCenter: parent.verticalCenter }
        Label {
            type: Livery.typeCaptionPointer
            color: root.parent?.look?.textTertiary ?? Livery.textTertiary
            text: "looking for networks"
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
            height: root.full ? contentHeight : Math.min(contentHeight, Spec.rest)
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
                            : modelData.connected ? "your network" : modelData.known ? "a network you know" : "a network"
                        text: failed && root.reason !== "password" ? "could not connect"
                            : !root.simple(modelData) && !modelData.known ? "needs a company sign-in" : ""
                        connected: modelData.connected
                        busy: modelData.stateChanging
                        locked: Network.locked(modelData) && !modelData.known
                        level: modelData.signalStrength
                        open: root.opened === modelData.name && !busy
                        onClicked: root.use(modelData)
                        onOpenChanged: if (open) Qt.callLater(() => list.show(place))

                        Row {
                            spacing: Livery.spaceIconLabel
                            visible: place.modelData.connected || (root.full && place.modelData.known && !place.failed)

                            Button {
                                size: Livery.sizeHeightDense
                                text: place.modelData.connected ? "disconnect" : "connect"
                                onClicked: {
                                    root.opened = "";
                                    if (place.modelData.connected)
                                        Network.leave(place.modelData);
                                    else
                                        Network.join(place.modelData, "");
                                }
                            }
                            HoldButton {
                                height: Livery.sizeHeightDense
                                text: "forget"
                                visible: root.full && place.modelData.known
                                onConfirmed: {
                                    root.opened = "";
                                    Network.forget(place.modelData);
                                }
                            }
                        }
                        Item {
                            width: parent.width
                            height: visible ? password.implicitHeight : 0
                            visible: !place.modelData.connected && !(root.full && place.modelData.known && !place.failed)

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
                                label: "password"
                                echoMode: TextInput.Password
                                help: place.failed ? "wrong password, try again" : ""
                                onAccepted: parent.send()
                                onVisibleChanged: if (visible) input.forceActiveFocus()
                            }
                            Button {
                                id: join
                                anchors.right: parent.right
                                readonly property Item box: password.input.parent
                                y: box.y + (box.height - height) / 2
                                kind: "primary"
                                text: "connect"
                                onClicked: parent.send()
                            }
                        }
                    }
                }
            }
        }
    }
}
