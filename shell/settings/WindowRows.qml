import QtQuick
import qs
import qs.kit
import qs.settings

// How niri lays windows out.
Cards {
    id: root

    readonly property var rows: [
        { name: "gaps", title: "Space between windows", hint: "And around them, in px", of: [0, 48, 2] },
        { name: "corner", title: "Rounded corners", hint: "In px; what is outside them is cut", of: [0, 32, 1] },
        { name: "ring", title: "Focus ring", hint: "A line around the window in use" },
        { name: "width", title: "Ring width", text: NiriFile.windowValue("ring") ? "In px" : "The focus ring is off", of: [1, 10, 1], needs: "ring" },
        { name: "follows", title: "Focus follows the mouse", hint: "The window under the pointer is the one in use" }
    ]

    function say(value: var): string {
        return typeof value === "boolean" ? value ? "On" : "Off" : String(value);
    }

    Component.onCompleted: NiriFile.refresh()

    NotYet {}
    Card {
        at: "left"
        visible: NiriFile.why !== ""

        SettingRow {
            title: "niri's config cannot be read"
            text: Pages.capital(NiriFile.why)
            error: true
        }
    }
    component Half: Card {
        id: half

        required property int first
        required property int count

        Repeater {
            model: half.count
            visible: false // the group counts its visible rows

            SettingRow {
                id: row

                required property int index
                readonly property var setting: root.rows[half.first + index]
                readonly property var value: NiriFile.windowValue(setting.name)
                readonly property var was: NiriFile.windowWas[setting.name]

                title: setting.title
                text: setting.text ?? ""
                hint: setting.hint ?? ""
                enabled: !setting.needs || NiriFile.windowValue(setting.needs)
                changed: value !== was
                delta: `${root.say(was)} → ${root.say(value)}`

                Loader {
                    sourceComponent: row.setting.of ? amount : flip
                }
                Component {
                    id: flip
                    Toggle {
                        on: row.value
                        Accessible.name: row.title
                        onToggled: on => NiriFile.setWindow(row.setting.name, on)
                    }
                }
                Component {
                    id: amount
                    Slider {
                        ground: look.bgGroup
                        from: row.setting.of[0]
                        to: row.setting.of[1]
                        step: row.setting.of[2]
                        value: row.value
                        text: String(row.value)
                        onMoved: to => NiriFile.setWindow(row.setting.name, Math.round(to))
                    }
                }
            }
        }
    }
    Half { at: "left"; first: 0; count: 2 }
    Half { at: "right"; first: 2; count: 3 }
}
