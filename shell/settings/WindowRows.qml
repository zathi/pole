import QtQuick
import qs
import qs.kit
import qs.settings

// How niri lays windows out. It changes nothing: it writes the lines.
Column {
    id: root

    readonly property var rows: [
        { name: "gaps", title: "space between windows", text: "and around them, in px", of: [0, 48, 2] },
        { name: "corner", title: "rounded corners", text: "in px; what is outside them is cut", of: [0, 32, 1] },
        { name: "ring", title: "focus ring", text: "a line around the window in use" },
        { name: "width", title: "ring width", text: NiriFile.windowValue("ring") ? "in px" : "the focus ring is off", of: [1, 10, 1], needs: "ring" },
        { name: "follows", title: "focus follows the mouse", text: "the window under the pointer is the one in use" }
    ]

    function say(value: var): string {
        return typeof value === "boolean" ? value ? "on" : "off" : String(value);
    }

    spacing: Spec.gap
    Component.onCompleted: NiriFile.refresh()

    Group {
        width: parent.width
        visible: NiriFile.why !== ""

        SettingRow {
            title: "niri's config cannot be read"
            text: NiriFile.why
            error: true
        }
    }
    Group {
        width: parent.width

        Repeater {
            model: root.rows.length
            visible: false // the group counts its visible rows

            SettingRow {
                id: row

                required property int index
                readonly property var setting: root.rows[index]
                readonly property var value: NiriFile.windowValue(setting.name)
                readonly property var was: NiriFile.windowWas[setting.name]

                title: setting.title
                text: setting.name === "follows" && was && !value ? "to turn it off, take focus-follows-mouse out of niri's config" : setting.text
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
    Lines {
        width: parent.width
        lines: NiriFile.windowLines
        home: "wayland.windowManager.niri.settings"
        file: "the layout and input blocks"
        note: "each one takes the place of the one with its name"
        onStartOver: NiriFile.windows = {}
    }
    Lines {
        width: parent.width
        label: "for the corners"
        idle: "the corners you pick above turn into a window rule here"
        lines: NiriFile.cornerLines
        home: "_children of wayland.windowManager.niri.settings, after the window rules there"
        file: "the end"
        onStartOver: NiriFile.dropWindow("corner")
    }
}
