import QtQuick
import qs.kit
import qs.config
import qs.settings

// Parts that are there or not, a switch each. The setting keeps the ones you took
// out, so that a part of a later Pole, or a new screen, is there from the start.
Card {
    id: root

    required property string name // the setting
    property var parts: [] // [key, title, text]
    property string none // when there are no parts to show

    readonly property var out: Draft.base[name]

    function put(key: string, on: bool): void {
        const known = parts.map(p => p[0]);
        const kept = out.filter(k => k !== key && !known.includes(k));
        Draft.put({ [name]: [...known.filter(k => k === key ? !on : out.includes(k)), ...kept] });
        Draft.show(name, key);
    }

    SettingRow {
        title: root.none
        visible: root.parts.length === 0
    }
    Repeater {
        model: root.parts
        visible: false // the card counts its visible rows

        SettingRow {
            id: row

            required property var modelData
            readonly property bool on: !root.out.includes(modelData[0])

            title: modelData[1]
            text: modelData[2] ?? ""
            least: Spec.orderRow
            changed: !on
            delta: "On → off"

            Toggle {
                on: row.on
                Accessible.name: row.title
                onToggled: on => root.put(row.modelData[0], on)
            }
        }
    }
}
