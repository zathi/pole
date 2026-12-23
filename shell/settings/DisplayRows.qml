import QtQuick
import Quickshell
import qs
import qs.kit
import qs.services
import qs.settings

// How each screen shows its picture, and the hours of the night light.
Cards {
    id: root

    // the one picked on the banner, or the first
    readonly property var screen: Pages.picked
    readonly property var rows: screen ? rowsOf(screen) : []
    readonly property var rotations: ["normal", "90", "180", "270"]

    function say(fact: string, value: var): string {
        return fact === "mode" ? value.replace("x", " × ") : fact === "rate" ? NiriFile.hertz(screen, value)
            : fact === "transform" ? ({ normal: "None", 90: "90°", 180: "180°", 270: "270°" })[value] ?? Pages.capital(value) : Pages.capital(String(value));
    }
    function rowsOf(s: var): var {
        const modes = s.modes.map(m => `${m.width}x${m.height}`);
        const rates = s.modes.filter(m => `${m.width}x${m.height}` === s.mode).map(m => m.refresh_rate);
        const scales = [...new Set([1, 1.25, 1.5, 1.75, 2, s.scale, NiriFile.kept.find(k => k.name === s.name).scale])];
        return [
            { fact: "mode", title: "Resolution", of: [...new Set(modes)], text: "" },
            { fact: "rate", title: "Refresh rate", of: [...new Set(rates)].sort((a, b) => b - a), text: "" },
            { fact: "vrr", title: "Variable refresh", of: ["off", "on demand", "on"],
                text: s.vrrReady ? "On demand is only for the windows with a rule that asks for it" : "This screen does not have it", none: !s.vrrReady },
            { fact: "scale", title: "Scale", of: scales.sort((a, b) => a - b), hint: "How big everything on it is" },
            { fact: "transform", title: "Rotation", text: "Counter-clockwise",
                of: rotations.includes(s.transform) ? rotations : [...rotations, s.transform] }
        ];
    }
    function set(s: var, fact: string, value: var): void {
        if (fact !== "mode")
            return NiriFile.setScreen(s.name, { [fact]: value });
        // the rate nearest to the one in use, of those this resolution has
        const rates = s.modes.filter(m => `${m.width}x${m.height}` === value).map(m => m.refresh_rate);
        NiriFile.setScreen(s.name, { mode: value, rate: rates.sort((a, b) => Math.abs(a - s.rate) - Math.abs(b - s.rate))[0] });
    }

    Component.onCompleted: NiriFile.refresh()

    NotYet {}
    Card {
        at: "left"
        label: root.screen ? [root.screen.name, root.screen.label.replace(root.screen.name, "").replace(/^\W+/, "")].filter(t => t !== "").join(" · ") : ""
        visible: root.rows.length > 0

        Repeater {
            model: root.rows.length
            visible: false // the card counts its visible rows

            SettingRow {
                id: row

                required property int index
                readonly property var setting: root.rows[index] ?? { fact: "mode", title: "", of: [], text: "" }
                readonly property var value: root.screen?.[setting.fact]
                readonly property var was: NiriFile.kept.find(s => s.name === root.screen?.name)?.[setting.fact]

                title: setting.title
                text: setting.text ?? ""
                hint: setting.hint ?? ""
                enabled: !setting.none
                changed: value !== was
                delta: `${root.say(setting.fact, was)} → ${root.say(setting.fact, value)}`

                Loader {
                    sourceComponent: row.setting.of.length > 5 || ["mode", "rate"].includes(row.setting.fact) ? list : few
                }
                Component {
                    id: list
                    Select {
                        width: Spec.pickWidth
                        model: row.setting.of.map(v => root.say(row.setting.fact, v))
                        current: row.setting.of.indexOf(row.value)
                        Accessible.name: row.title
                        onChosen: i => root.set(root.screen, row.setting.fact, row.setting.of[i])
                    }
                }
                Component {
                    id: few
                    Segmented {
                        model: row.setting.of.map(v => root.say(row.setting.fact, v))
                        current: row.setting.of.indexOf(row.value)
                        Accessible.name: row.title
                        onChosen: i => root.set(root.screen, row.setting.fact, row.setting.of[i])
                    }
                }
            }
        }
    }
    Card {
        at: "left"
        visible: NiriFile.off.length > 0 || NiriFile.why !== ""

        SettingRow {
            title: "niri's config cannot be read"
            text: Pages.capital(NiriFile.why)
            error: true
            visible: NiriFile.why !== ""
        }
        Repeater {
            model: NiriFile.off
            visible: false // the card counts its visible rows

            SettingRow {
                required property var modelData
                title: modelData.name
                text: "This screen is off"
                enabled: false
            }
        }
    }
    Card {
        at: "right"

        Setting { name: "nightLight" }
        Setting {
            name: "nightWarmth"
            visible: Pages.shows(name)
        }
        Hours {
            title: "The hours of the night"
            text: "It starts and ends at once"
            from: "nightFrom"
            to: "nightTo"
            lit: Livery.signalNight
            starts: "Warm"
            ends: "As before"
            visible: Draft.base.nightLight
        }
        SettingRow {
            title: "It is not working"
            text: NightLight.why
            error: true
            visible: Draft.base.nightLight && NightLight.why !== ""
        }
    }
}
