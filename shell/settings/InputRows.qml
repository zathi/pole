import QtQuick
import qs
import qs.kit
import qs.settings

// Keyboard, mouse and touchpad, as niri's config has them. It changes nothing: it
// writes the lines.
Column {
    id: root

    property string query
    readonly property bool any: query === "" || groups.some(g => g.rows.length > 0)

    // usual: what niri does when the config says nothing. of: values, or a slider's from, to, step.
    readonly property var groups: [
        { title: "keyboard", rows: [
            { name: "keyboard/xkb/layout", title: "layouts", text: "short names separated by commas, such as us,br", usual: "", kind: "words" },
            { name: "switch", title: "switch layout with", text: NiriFile.inputValue("keyboard/xkb/layout", "").includes(",") ? "" : "there is only one layout",
                none: !NiriFile.inputValue("keyboard/xkb/layout", "").includes(","), usual: "", kind: "option", starts: "grp:",
                of: ["", "grp:alt_shift_toggle", "grp:ctrl_shift_toggle"], names: ["nothing", "alt shift", "ctrl shift"] },
            { name: "caps", title: "caps lock as", text: "", usual: "", kind: "option", starts: "caps:|ctrl:nocaps",
                of: ["", "caps:escape", "ctrl:nocaps", "caps:backspace"], names: ["caps lock", "esc", "ctrl", "backspace"] },
            { name: "keyboard/numlock", title: "num lock at start", text: "", usual: false, kind: "flip" },
            { name: "keyboard/repeat-delay", title: "repeat after", text: "how long a key is held first, in ms", usual: Spec.repeatDelay, kind: "amount", of: [150, 1000, 50] },
            { name: "keyboard/repeat-rate", title: "repeat rate", text: "times a second", usual: Spec.repeatRate, kind: "amount", of: [5, 80, 5] }
        ] },
        { title: "mouse", rows: [
            { name: "mouse/accel-speed", title: "speed", text: "0 is the mouse's own", usual: 0, kind: "amount", of: [-1, 1, 0.1] },
            { name: "mouse/accel-profile", title: "acceleration", text: "adaptive goes further when you move fast", usual: "adaptive", kind: "pick", of: ["adaptive", "flat"] },
            { name: "mouse/natural-scroll", title: "natural scroll", text: "the page follows the wheel, as on a phone", usual: false, kind: "flip" },
            { name: "mouse/left-handed", title: "left-handed", text: "swaps the two buttons", usual: false, kind: "flip" }
        ] },
        { title: "touchpad", rows: [
            { name: "touchpad/tap", title: "tap to click", text: "", usual: false, kind: "flip" },
            { name: "touchpad/natural-scroll", title: "natural scroll", text: "the page follows your fingers", usual: false, kind: "flip" },
            { name: "touchpad/dwt", title: "off while typing", text: "", usual: false, kind: "flip" },
            { name: "touchpad/accel-speed", title: "speed", text: "0 is the touchpad's own", usual: 0, kind: "amount", of: [-1, 1, 0.1] }
        ].map(r => NiriFile.touchpad ? r : Object.assign(r, { none: true, text: "this computer has no touchpad" })) }
    ].map(g => ({ title: g.title, rows: g.rows.filter(r => query === "" || Pages.has([g.title, r.title, r.text].join(" "), query)) }))

    // one of the xkb options, which live together in one text
    function optionOf(row: var, all: string): string {
        return all.split(",").find(o => new RegExp(`^(${row.starts})`).test(o)) ?? "";
    }
    function valueOf(row: var): var {
        return row.kind === "option" ? optionOf(row, NiriFile.inputValue("keyboard/xkb/options", "")) : NiriFile.inputValue(row.name, row.usual);
    }
    function wasOf(row: var): var {
        return row.kind === "option" ? optionOf(row, NiriFile.written("keyboard/xkb/options") ?? "") : NiriFile.written(row.name) ?? row.usual;
    }
    function set(row: var, value: var): void {
        if (row.kind !== "option")
            return NiriFile.setInput(row.name, value, row.usual);
        const all = NiriFile.inputValue("keyboard/xkb/options", "").split(",").filter(o => o !== "");
        const old = optionOf(row, all.join(","));
        const at = all.indexOf(old);
        const next = at < 0 ? [...all, value] : all.map((o, i) => i === at ? value : o);
        NiriFile.setInput("keyboard/xkb/options", next.filter(o => o !== "").join(","), "");
    }
    function say(row: var, value: var): string {
        if (row.kind === "option")
            return row.names[row.of.indexOf(value)] ?? value;
        return row.kind === "flip" ? (value ? "on" : "off") : value === "" ? "none" : String(value);
    }

    spacing: Spec.gap
    Component.onCompleted: NiriFile.refresh()

    Repeater {
        model: 3

        Column {
            id: group

            required property int index
            readonly property var entry: root.groups[index]

            width: root.width
            spacing: Spec.labelGap
            visible: entry.rows.length > 0

            SmallLabel { text: group.entry.title }
            Group {
                width: parent.width

                Repeater {
                    model: group.entry.rows.length
                    visible: false // the group counts its visible rows

                    SettingRow {
                        id: row

                        required property int index
                        readonly property var setting: group.entry.rows[index] ?? { kind: "", title: "", text: "", name: "", of: [], usual: "" }
                        readonly property var value: root.valueOf(setting)
                        readonly property var was: root.wasOf(setting)

                        title: setting.title
                        text: setting.text
                        enabled: !setting.none
                        changed: value !== was
                        delta: setting.kind === "words" || width < Spec.deltaWidth ? "" : `${root.say(setting, was)} → ${root.say(setting, value)}`

                        Loader {
                            sourceComponent: ({ flip, amount, words, pick, option: pick })[row.setting.kind] ?? null
                        }
                        Component {
                            id: flip
                            Toggle {
                                on: row.value === true
                                Accessible.name: row.title
                                onToggled: on => root.set(row.setting, on)
                            }
                        }
                        Component {
                            id: pick
                            Segmented {
                                model: row.setting.of.map(v => root.say(row.setting, v))
                                current: row.setting.of.indexOf(row.value)
                                Accessible.name: row.title
                                onChosen: i => root.set(row.setting, row.setting.of[i])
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
                                text: String(Number(row.value))
                                // steps of 0.1 pick up dust
                                onMoved: to => root.set(row.setting, Number(to.toFixed(2)))
                            }
                        }
                        Component {
                            id: words
                            Field {
                                id: field

                                readonly property string kept: row.value

                                input.Accessible.name: row.title
                                onKeptChanged: text = kept
                                Component.onCompleted: text = kept

                                Connections {
                                    target: field.input
                                    function onEditingFinished(): void {
                                        const next = field.text.split(",").map(l => l.trim()).filter(l => l !== "").join(",");
                                        if (next !== field.kept)
                                            root.set(row.setting, next);
                                        field.text = field.kept;
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    Group {
        width: parent.width
        visible: root.query === "" && NiriFile.why !== ""

        SettingRow {
            title: "niri's config cannot be read"
            text: NiriFile.why
            error: true
        }
    }
    Lines {
        width: parent.width
        visible: root.query === ""
        lines: NiriFile.inputLines
        home: "wayland.windowManager.niri.settings"
        file: "the input block"
        note: "each one takes the place of the one with its name"
        onStartOver: NiriFile.input = {}
    }
}
