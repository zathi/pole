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

    property string query
    readonly property string name: Pages.open
    readonly property var set: Config.profileSet(name)
    readonly property var when: Profiles.when(name)
    readonly property var changes: Config.inProfiles.filter(n => n in set && (query === "" || Pages.matches(n, query)))
    readonly property var others: Config.inProfiles.filter(n => !(n in set))
    readonly property bool times: query === "" || Pages.has("when hours screen network power fullscreen game first", query)
    readonly property bool any: times || changes.length > 0

    readonly property var outputs: ["", ...new Set([...Quickshell.screens.map(s => s.name), when.screen ?? ""])].filter((s, i) => i === 0 || s !== "")
    readonly property var powers: ["", "saver", "battery"]
    readonly property var fulls: ["", "game", "app"]

    // "" takes it out
    function say(change: var): void {
        const next = {};
        for (const key in change)
            next[key] = change[key] === "" ? null : change[key];
        Profiles.edit(name, { when: next });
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
        visible: root.query === "" || root.changes.length > 0

        SmallLabel { text: "what it changes" }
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
                        text: "remove"
                        onClicked: Config.setProfile(root.name, { set: { [change.modelData]: null } })
                    }
                }
            }
            SettingRow {
                title: "change something"
                text: "it starts as it is on its own page"
                visible: root.query === "" && root.others.length > 0

                Select {
                    width: Spec.pickWidth
                    model: root.others.map(n => Pages.settings[n].title)
                    current: -1
                    Accessible.name: "change something"
                    onChosen: i => Config.setProfile(root.name, { set: { [root.others[i]]: Config.base[root.others[i]] } })
                }
            }
        }
    }

    Column {
        width: parent.width
        spacing: Spec.labelGap
        visible: root.times

        SmallLabel { text: "when it comes on by itself: any of these" }
        Group {
            width: parent.width

            SettingRow {
                title: "between"
                text: "such as 22:00 and 6:30; empty is never"
                changed: Profiles.minutes(root.when.from) >= 0 && Profiles.minutes(root.when.to) >= 0

                Row {
                    spacing: Livery.spaceControls

                    Repeater {
                        model: ["from", "to"]

                        Words {
                            required property string modelData
                            width: Spec.hourWidth
                            mono: true
                            called: modelData
                            kept: root.when[modelData] ?? ""
                            rule: text => text.trim() === "" || Profiles.minutes(text.trim()) >= 0 ? "" : "like 22:00"
                            onSaid: to => root.say({ [modelData]: to })
                        }
                    }
                }
            }
            SettingRow {
                title: "a screen is connected"
                changed: (root.when.screen ?? "") !== ""

                Select {
                    width: Spec.pickWidth
                    model: root.outputs.map(s => s || "none")
                    current: root.outputs.indexOf(root.when.screen ?? "")
                    Accessible.name: "a screen is connected"
                    onChosen: i => root.say({ screen: root.outputs[i] })
                }
            }
            SettingRow {
                title: "you are on this network"
                text: Network.connected && Network.name !== root.when.network && !Privacy.hides("networks") ? `now on ${Network.name}` : ""
                changed: (root.when.network ?? "") !== ""

                Words {
                    width: Spec.nameWidth
                    called: "network"
                    kept: root.when.network ?? ""
                    echoMode: Privacy.hides("networks") ? TextInput.Password : TextInput.Normal
                    onSaid: to => root.say({ network: to })
                }
            }
            SettingRow {
                title: "power"
                changed: (root.when.power ?? "") !== ""

                Segmented {
                    model: ["never", "power saver", "on battery"]
                    current: Math.max(0, root.powers.indexOf(root.when.power ?? ""))
                    Accessible.name: "power"
                    onChosen: i => root.say({ power: root.powers[i] })
                }
            }
            SettingRow {
                title: "full screen"
                text: "steam and gamescope are games, and so are the ones on island & bar"
                changed: (root.when.full ?? "") !== ""

                Segmented {
                    model: ["never", "a game", "any window"]
                    current: Math.max(0, root.fulls.indexOf(root.when.full ?? ""))
                    Accessible.name: "full screen"
                    onChosen: i => root.say({ full: root.fulls[i] })
                }
            }
            SettingRow {
                title: "priority"
                text: "when the time of more than one has come, p1 wins"

                Segmented {
                    model: ["p1", "p2", "p3"]
                    current: Profiles.rank(root.name) - 1
                    Accessible.name: "priority"
                    onChosen: i => Profiles.edit(root.name, { rank: i + 1 })
                }
            }
        }
    }
}
