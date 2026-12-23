import QtQuick
import qs
import qs.kit
import qs.services
import qs.settings

// What is connected to this computer.
Hero {
    id: root

    readonly property var connected: Bluetooth.on ? Bluetooth.mine.filter(d => d.connected) : []

    label: "bluetooth"
    title: connected.map(d => d.name).join(", ") || (Bluetooth.available && !Bluetooth.on ? "off" : "no device")
    titleColor: connected.length > 0 ? Livery.textPrimary : Livery.textTertiary
    caption: !Bluetooth.available ? Bluetooth.why : !Bluetooth.on ? "bluetooth is off"
        : connected.length === 0 ? "nothing connected" : connected.length === 1 ? "1 device connected" : `${connected.length} devices connected`
    aside: Bluetooth.on ? "other devices see this computer only while this page is open" : ""
}
