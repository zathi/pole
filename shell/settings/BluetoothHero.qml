import QtQuick
import qs
import qs.kit
import qs.services
import qs.settings

// What is connected to this computer.
Hero {
    id: root

    readonly property var connected: Bluetooth.on ? Bluetooth.mine.filter(d => d.connected) : []

    shaded: false
    caption: !Bluetooth.available ? Bluetooth.why : !Bluetooth.on ? "bluetooth is off"
        : connected.length === 0 ? "nothing connected" : connected.length === 1 ? "1 device connected" : `${connected.length} devices connected`

    Label {
        x: Spec.padding
        y: Spec.padding
        width: parent.width - 2 * x
        wrapMode: Text.WordWrap
        maximumLineCount: Spec.heroLines
        elide: Text.ElideRight
        type: Livery.typeDisplaySPointer
        color: root.connected.length > 0 ? Dark.textPrimary : Dark.textTertiary
        text: root.connected.map(d => d.name).join(", ") || "no device"
    }
}
