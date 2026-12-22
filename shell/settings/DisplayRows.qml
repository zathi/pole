import QtQuick
import Quickshell
import qs
import qs.kit
import qs.settings

// How each screen shows its picture. It changes nothing: it writes the lines.
Column {
    id: root

    property string query
    readonly property bool any: query === "" || groups.some(g => g.rows.length > 0)
    readonly property var groups: NiriFile.screens.map(s => ({ screen: s, rows: rowsOf(s) }))
    readonly property var rotations: ["normal", "90", "180", "270"]

    function say(fact: string, value: var): string {
        return fact === "mode" ? value.replace("x", " × ") : fact === "rate" ? `${(value / 1000).toFixed(value % 1000 ? 2 : 0)} hz`
            : fact === "transform" ? ({ normal: "none", 90: "90°", 180: "180°", 270: "270°" })[value] ?? value : String(value);
    }
    function rowsOf(s: var): var {
        const modes = s.modes.map(m => `${m.width}x${m.height}`);
        const rates = s.modes.filter(m => `${m.width}x${m.height}` === s.mode).map(m => m.refresh_rate);
        const scales = [...new Set([1, 1.25, 1.5, 1.75, 2, s.scale, NiriFile.kept.find(k => k.name === s.name).scale])];
        return [
            { fact: "mode", title: "resolution", of: [...new Set(modes)], text: "" },
            { fact: "rate", title: "refresh rate", of: [...new Set(rates)].sort((a, b) => b - a), text: "" },
            { fact: "vrr", title: "variable refresh rate", of: ["off", "on demand", "on"],
                text: s.vrrReady ? "on demand is only for the windows with a rule that asks for it" : "this screen does not have it", none: !s.vrrReady },
            { fact: "scale", title: "scale", of: scales.sort((a, b) => a - b), text: "how big everything on it is" },
            { fact: "transform", title: "rotation", text: "counter-clockwise",
                of: rotations.includes(s.transform) ? rotations : [...rotations, s.transform] }
        ].filter(r => query === "" || Pages.has([s.label, r.title, r.text].join(" "), query));
    }
    function set(s: var, fact: string, value: var): void {
        if (fact !== "mode")
            return NiriFile.setScreen(s.name, { [fact]: value });
        // the rate nearest to the one in use, of those this resolution has
        const rates = s.modes.filter(m => `${m.width}x${m.height}` === value).map(m => m.refresh_rate);
        NiriFile.setScreen(s.name, { mode: value, rate: rates.sort((a, b) => Math.abs(a - s.rate) - Math.abs(b - s.rate))[0] });
    }

    spacing: Spec.gap
    Component.onCompleted: NiriFile.refresh()

    Repeater {
        model: ScriptModel { values: root.groups.map(g => g.screen.name) }

        Column {
            id: group

            required property int index
            required property string modelData
            readonly property var entry: root.groups[index] ?? { screen: null, rows: [] }

            width: root.width
            spacing: Spec.labelGap
            visible: entry.rows.length > 0

            SmallLabel { text: group.entry.screen?.label ?? "" }
            Group {
                width: parent.width

                Repeater {
                    model: group.entry.rows.length
                    visible: false // the group counts its visible rows

                    SettingRow {
                        id: row

                        required property int index
                        readonly property var setting: group.entry.rows[index] ?? { fact: "mode", title: "", of: [], text: "" }
                        readonly property var value: group.entry.screen?.[setting.fact]
                        readonly property var was: NiriFile.kept.find(s => s.name === group.modelData)?.[setting.fact]

                        title: setting.title
                        text: setting.text
                        enabled: !setting.none
                        changed: value !== was
                        delta: width < Spec.deltaWidth ? "" : `${root.say(setting.fact, was)} → ${root.say(setting.fact, value)}`

                        Loader {
                            sourceComponent: row.setting.of.length > 4 || ["mode", "rate"].includes(row.setting.fact) ? list : few
                        }
                        Component {
                            id: list
                            Select {
                                width: Spec.pickWidth
                                model: row.setting.of.map(v => root.say(row.setting.fact, v))
                                current: row.setting.of.indexOf(row.value)
                                Accessible.name: row.title
                                onChosen: i => root.set(group.entry.screen, row.setting.fact, row.setting.of[i])
                            }
                        }
                        Component {
                            id: few
                            Segmented {
                                model: row.setting.of.map(v => root.say(row.setting.fact, v))
                                current: row.setting.of.indexOf(row.value)
                                Accessible.name: row.title
                                onChosen: i => root.set(group.entry.screen, row.setting.fact, row.setting.of[i])
                            }
                        }
                    }
                }
            }
        }
    }

    Group {
        width: parent.width
        visible: root.query === "" && (NiriFile.off.length > 0 || NiriFile.why !== "")

        SettingRow {
            title: "niri's config cannot be read"
            text: NiriFile.why
            error: true
            visible: NiriFile.why !== ""
        }
        Repeater {
            model: NiriFile.off
            visible: false // the group counts its visible rows

            SettingRow {
                required property var modelData
                title: modelData.name
                text: "this screen is off"
                enabled: false
            }
        }
    }

    Lines {
        width: parent.width
        visible: root.query === ""
        lines: NiriFile.displayLines
        home: "_children of wayland.windowManager.niri.settings"
        file: "the top level"
        note: "each one takes the place of the block that screen has now"
        onStartOver: NiriFile.displays = {}
    }
}
