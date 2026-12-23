import QtQuick
import Quickshell
import qs.services
import qs.center

// Where the sound comes out.
List {
    id: root

    // how it is connected, in a word
    function kind(node: var): string {
        const p = node.properties, name = `${node.name} ${node.description}`;
        return p["device.api"] === "bluez5" || node.name.startsWith("bluez") ? "Bluetooth"
            : /hdmi|displayport/i.test(name) ? "HDMI" : /usb/i.test(`${node.name} ${p["device.bus"]}`) ? "USB"
            : /iec958|s\/?pdif/i.test(name) ? "Digital" : /analog/i.test(name) ? "Analogue" : "";
    }

    empty: Audio.sinks.length === 0 ? Audio.why || "No sound device" : ""

    Repeater {
        model: ScriptModel { values: [...Audio.sinks] }

        PartRow {
            required property var modelData
            name: Audio.nameOf(modelData)
            text: root.kind(modelData)
            chosen: Audio.sink === modelData
            say: chosen ? "In use" : "Use"
            onClicked: Audio.useSink(modelData)
        }
    }
}
