import QtQuick
import Quickshell
import Quickshell.Bluetooth as Bluez
import qs
import qs.kit
import qs.services
import qs.panels

// Your devices, and the ones nearby. This computer is seen, and looks around,
// only while the page is open.
Column {
    id: root

    property bool full: false // in Settings: no head, as tall as it needs, and what is known can be forgotten
    property var opened: null // the device with more under it

    signal back

    function look(): void {
        if (Bluetooth.on)
            Bluetooth.scan(true);
    }

    spacing: Livery.spaceControls
    Component.onCompleted: {
        look();
        if (!full)
            head.take();
    }
    Component.onDestruction: if (Bluetooth.on) Bluetooth.scan(false)

    Connections {
        target: Bluetooth
        function onOnChanged(): void { root.look(); }
    }

    PageHead {
        id: head
        title: "Bluetooth"
        visible: !root.full
        on: Bluetooth.on
        usable: Bluetooth.available && !Bluetooth.blocked
        onBack: root.back()
        onToggled: on => Bluetooth.set(on)
    }
    EmptyState {
        anchors.horizontalCenter: parent.horizontalCenter
        text: !Bluetooth.available ? Bluetooth.why : Bluetooth.blocked ? "A switch on this computer turned it off" : "Bluetooth is off"
        visible: !Bluetooth.on
    }
    ScrollArea {
        id: list
        width: parent.width
        height: root.full ? contentHeight : Math.min(contentHeight, Spec.rest)
        contentHeight: rows.height
        clip: interactive
        visible: Bluetooth.on

        Column {
            id: rows
            width: parent.width
            spacing: Livery.spaceIconLabel

            SmallLabel { text: "My devices"; visible: Bluetooth.mine.length > 0 }
            Devices { devices: Bluetooth.mine }
            Row {
                spacing: Livery.spaceIconLabel

                SmallLabel { text: "Nearby" }
                Loading {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: Bluetooth.scanning
                }
            }
            Devices { devices: Bluetooth.nearby }
        }
    }

    component Devices: Rectangle {
        id: group

        property var devices: []

        width: parent.width
        height: column.height
        radius: Livery.radiusControlL
        color: Livery.bgGroup
        visible: devices.length > 0

        Column {
            id: column
            width: parent.width

            Repeater {
                model: ScriptModel { values: group.devices }

                Place {
                    id: place

                    required property var modelData
                    readonly property int battery: Bluetooth.battery(modelData)

                    name: modelData.name
                    connected: modelData.connected
                    busy: modelData.pairing || [Bluez.BluetoothDeviceState.Connecting,
                        Bluez.BluetoothDeviceState.Disconnecting].includes(modelData.state)
                    level: battery < 0 ? -1 : battery / 100
                    numbered: true
                    open: root.opened === modelData
                    onClicked: root.full && modelData.paired ? root.opened = open ? null : modelData
                        : modelData.connected ? modelData.disconnect()
                        : modelData.paired ? modelData.connect() : modelData.pair()

                    Row {
                        spacing: Livery.spaceIconLabel

                        Button {
                            size: Livery.sizeHeightDense
                            text: place.connected ? "Disconnect" : "Connect"
                            onClicked: place.connected ? place.modelData.disconnect() : place.modelData.connect()
                        }
                        HoldButton {
                            height: Livery.sizeHeightDense
                            text: "Forget"
                            onConfirmed: place.modelData.forget()
                        }
                    }
                }
            }
        }
    }
}
