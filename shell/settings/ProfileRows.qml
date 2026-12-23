import QtQuick
import Quickshell
import qs
import qs.kit
import qs.config
import qs.services
import qs.settings

// What one profile changes, and when its time comes.
Column {
    id: root

    readonly property string name: Pages.open
    readonly property var set: Draft.profileSet(name)
    readonly property var when: Config.isSet(Draft.profiles[name]?.when) ? Draft.profiles[name].when : ({})
    readonly property int rank: [1, 2, 3].includes(Draft.profiles[name]?.rank) ? Draft.profiles[name].rank : 2
    readonly property var changes: Config.inProfiles.filter(n => n in set)
    readonly property var others: Config.inProfiles.filter(n => !(n in set))

    readonly property var outputs: ["", ...new Set([...Quickshell.screens.map(s => s.name), when.screen ?? ""])].filter((s, i) => i === 0 || s !== "")
    readonly property var powers: ["", "saver", "battery"]
    readonly property var fulls: ["", "game", "app"]

    // "" takes it out
    function say(change: var): void {
        const next = {};
        for (const key in change)
            next[key] = change[key] === "" ? null : change[key];
        Draft.setProfile(name, { when: next });
    }

    spacing: Spec.gap

    component Words: Field {
        id: words

        property string kept
        property string called

        signal said(string to)

        input.Accessible.name: called
        onKeptChanged: text = kept
        Component.onCompleted: text = kept

        Connections {
            target: words.input
            function onEditingFinished(): void {
                if (words.text.trim() !== words.kept && words.verify())
                    words.said(words.text.trim());
            }
        }
    }

    Column {
        width: parent.width
        spacing: Spec.labelGap

        SmallLabel { text: "What it changes" }
        Group {
            width: parent.width

            Repeater {
                model: ScriptModel { values: root.changes }
                visible: false // the group counts its visible rows

                Setting {
                    id: change

                    required property string modelData
                    name: modelData
                    profile: root.name
                    delta: ""

                    Button {
                        anchors.verticalCenter: parent.verticalCenter
                        size: Livery.sizeHeightDense
                        kind: "ghost"
                        text: "Remove"
                        onClicked: Draft.setProfile(root.name, { set: { [change.modelData]: null } })
                    }
                }
            }
            SettingRow {
                title: "Change something"
                text: "It starts as it is on its own page"
                visible: root.others.length > 0

                Select {
                    width: Spec.pickWidth
                    model: root.others.map(n => Pages.settings[n].title)
                    current: -1
                    Accessible.name: "Change something"
                    onChosen: i => {
                        const name = root.others[i];
                        Draft.setProfile(root.name, { set: { [name]: Draft.base[name] } });
                        Draft.show(name, "");
                    }
                }
            }
        }
    }

    Column {
        width: parent.width
        spacing: Spec.labelGap

        SmallLabel { text: "When it comes on by itself: any of these" }
        Group {
            width: parent.width

            SettingRow {
                title: "Between"
                text: "Such as 22:00 and 6:30; empty is never"
                changed: Profiles.minutes(root.when.from) >= 0 && Profiles.minutes(root.when.to) >= 0

                Row {
                    spacing: Livery.spaceControls

                    Repeater {
                        model: ["from", "to"]

                        Words {
                            required property string modelData
                            width: Spec.hourWidth
                            mono: true
                            called: Pages.capital(modelData)
                            kept: root.when[modelData] ?? ""
                            rule: text => text.trim() === "" || Profiles.minutes(text.trim()) >= 0 ? "" : "Like 22:00"
                            onSaid: to => root.say({ [modelData]: to })
                        }
                    }
                }
            }
            SettingRow {
                title: "A screen is connected"
                changed: (root.when.screen ?? "") !== ""

                Select {
                    width: Spec.pickWidth
                    model: root.outputs.map(s => s || "None")
                    current: root.outputs.indexOf(root.when.screen ?? "")
                    Accessible.name: "A screen is connected"
                    onChosen: i => root.say({ screen: root.outputs[i] })
                }
            }
            SettingRow {
                title: "You are on this network"
                text: Network.connected && Network.name !== root.when.network && !Privacy.hides("networks") ? `Now on ${Network.name}` : ""
                changed: (root.when.network ?? "") !== ""

                Words {
                    width: Spec.nameWidth
                    called: "Network"
                    kept: root.when.network ?? ""
                    echoMode: Privacy.hides("networks") ? TextInput.Password : TextInput.Normal
                    onSaid: to => root.say({ network: to })
                }
            }
            SettingRow {
                title: "Power"
                changed: (root.when.power ?? "") !== ""

                Segmented {
                    model: ["Never", "Power saver", "On battery"]
                    current: Math.max(0, root.powers.indexOf(root.when.power ?? ""))
                    Accessible.name: "Power"
                    onChosen: i => root.say({ power: root.powers[i] })
                }
            }
            SettingRow {
                title: "Full screen"
                text: "Steam and gamescope are games, and so are the ones on the island page"
                changed: (root.when.full ?? "") !== ""

                Segmented {
                    model: ["Never", "A game", "Any window"]
                    current: Math.max(0, root.fulls.indexOf(root.when.full ?? ""))
                    Accessible.name: "Full screen"
                    onChosen: i => root.say({ full: root.fulls[i] })
                }
            }
            SettingRow {
                title: "Priority"
                text: "When the time of more than one has come, P1 wins"

                Segmented {
                    model: ["P1", "P2", "P3"]
                    current: root.rank - 1
                    Accessible.name: "Priority"
                    onChosen: i => Draft.setProfile(root.name, { rank: i + 1 })
                }
            }
        }
    }
}
