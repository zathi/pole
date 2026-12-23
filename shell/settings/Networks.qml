import QtQuick
import Quickshell
import Quickshell.Networking as Net
import qs
import qs.kit
import qs.config
import qs.services
import qs.settings

// The networks around, a row each. It looks for them only while it is open. A password
// goes straight to NetworkManager and is never kept here.
Column {
    id: root

    property string opened: "" // the network with more under it
    property string wrong: "" // the network that did not connect
    property string reason: ""

    // one Pole can join: with a password or none
    function simple(network: var): bool {
        const T = Net.WifiSecurityType;
        return [T.Open, T.Owe, T.Wpa2Psk, T.WpaPsk, T.Sae].includes(network.security);
    }
    function join(network: var, password: string): void {
        wrong = "";
        opened = "";
        Network.join(network, password);
    }
    function look(): void {
        Network.scan(Network.wifiOn);
    }

    width: parent?.width ?? 0
    Component.onCompleted: look()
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

    SettingRow {
        title: "Looking for networks"
        loading: true
        visible: Network.wifiOn && Network.networks.length === 0
    }
    Repeater {
        id: each
        model: ScriptModel { values: Network.wifiOn ? Network.networks : [] }

        Item {
            id: place

            required property var modelData
            required property int index
            readonly property bool failed: root.wrong === modelData.name
            readonly property bool here: modelData.connected
            // what is known is joined at once, and can be forgotten
            readonly property bool known: modelData.known && !(failed && root.reason === "password")
            readonly property bool asks: Network.locked(modelData) && !known
            readonly property bool open: root.opened === modelData.name && !here && !modelData.stateChanging

            width: parent.width
            height: body.height

            Rectangle {
                width: parent.width
                height: Spec.line
                color: Livery.lineSubtle
                visible: place.index > 0
            }
            Column {
                id: body
                width: parent.width

                SettingRow {
                    title: !Privacy.hides("networks") ? place.modelData.name
                        : place.here ? "Your network" : place.modelData.known ? "A network you know" : "A network"
                    text: place.failed && root.reason !== "password" ? "Could not connect"
                        : !root.simple(place.modelData) && !place.modelData.known ? "Needs a company sign-in"
                        : !Network.locked(place.modelData) ? "Open" : "With a password"
                    loading: place.modelData.stateChanging
                    error: place.failed && root.reason !== "password"
                    lead: Signal {
                        width: Spec.signalRow
                        height: width
                        strong: place.modelData.signalStrength
                    }
                    Row {
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: Livery.spaceIconLabel
                        visible: place.here

                        Point {
                            anchors.verticalCenter: parent.verticalCenter
                            implicitWidth: Spec.point
                            implicitHeight: Spec.point
                            flag: Livery.signalOk
                        }
                        Label {
                            type: Livery.typeCaptionPointer
                            color: Livery.textSecondary
                            text: "In use"
                        }
                    }
                    Button {
                        kind: "ghost"
                        icon: "down"
                        tip: "More"
                        open: place.open
                        visible: !place.here && place.known
                        onClicked: root.opened = place.open ? "" : place.modelData.name
                    }
                    Button {
                        text: "Connect"
                        visible: !place.here && (place.modelData.known || root.simple(place.modelData))
                        onClicked: {
                            if (place.asks)
                                root.opened = place.open ? "" : place.modelData.name;
                            else
                                root.join(place.modelData, "");
                        }
                    }
                }
                SettingRow {
                    title: "Forget this network"
                    text: "Its password goes too"
                    visible: place.open && place.known

                    HoldButton {
                        text: "Forget"
                        onConfirmed: {
                            root.opened = "";
                            Network.forget(place.modelData);
                        }
                    }
                }
                Item {
                    width: parent.width
                    height: password.implicitHeight + Livery.spacePanel
                    visible: place.open && place.asks

                    function send(): void {
                        if (password.text === "")
                            return;
                        root.join(place.modelData, password.text);
                        password.text = "";
                    }

                    Field {
                        id: password
                        x: Livery.spacePanel
                        width: parent.width - 2 * x - send.width - Livery.spaceIconLabel
                        label: "Password"
                        echoMode: TextInput.Password
                        help: place.failed ? "Wrong password, try again" : ""
                        onAccepted: parent.send()
                        onVisibleChanged: if (visible) input.forceActiveFocus()
                    }
                    Button {
                        id: send
                        anchors.right: parent.right
                        anchors.rightMargin: Livery.spacePanel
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
