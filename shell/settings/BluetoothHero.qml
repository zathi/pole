import QtQuick
import qs
import qs.kit
import qs.services
import qs.settings

// What is connected to this computer.
Hero {
    id: root

    readonly property var connected: Bluetooth.on ? Bluetooth.mine.filter(d => d.connected) : []

    label: "Bluetooth"
    title: connected.map(d => d.name).join(", ") || (Bluetooth.available && !Bluetooth.on ? "Off" : "No device")
    titleColor: connected.length > 0 ? Livery.textPrimary : Livery.textTertiary
    caption: !Bluetooth.available ? Bluetooth.why : !Bluetooth.on ? "Bluetooth is off"
        : connected.length === 0 ? "Nothing connected" : connected.length === 1 ? "1 device connected" : `${connected.length} devices connected`
    aside: Bluetooth.on ? "Other devices see this computer only while this page is open" : ""
}
