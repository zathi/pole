import QtQuick
import Quickshell
import qs
import qs.kit
import qs.launcher as Launcher
import qs.settings

// What the search looks in, the apps it does not show, and what is remembered.
Column {
    id: root

    readonly property var mine: Draft.base.hiddenApps
    readonly property var others: DesktopEntries.applications.values.filter(a => !a.noDisplay && !mine.includes(a.id)).sort((a, b) => a.name.localeCompare(b.name))
    readonly property int remembered: Object.keys(Launcher.Memory.picks).length

    function hide(ids: var, about: string): void {
        Draft.put({ hiddenApps: ids });
        Draft.show("hiddenApps", about);
    }

    spacing: Spec.gap

    Parts {
        width: parent.width
        name: "searchOff"
        label: "what the search looks in"
        parts: [["files", "files", "off, / still finds them"], ["windows", "open windows", "off, @ still finds them"],
            ["settings", "volume, brightness and other switches", ""], ["calculator", "calculator", "what starts with ="]]
    }
    Column {
        width: parent.width
        spacing: Spec.labelGap

        SmallLabel { text: "apps the search does not show" }
        Group {
            width: parent.width

            Repeater {
                model: ScriptModel { values: root.mine }
                visible: false // the group counts its visible rows

                SettingRow {
                    id: app

                    required property string modelData
                    title: Pages.nameOf(modelData)

                    Button {
                        size: Livery.sizeHeightDense
                        text: "show again"
                        onClicked: root.hide(root.mine.filter(a => a !== app.modelData), app.modelData)
                    }
                }
            }
            SettingRow {
                title: "hide an app"
                text: "it can still be pinned and opened by others"

                Select {
                    width: Spec.pickWidth
                    model: root.others.map(a => a.name)
                    current: -1
                    Accessible.name: "hide an app"
                    onChosen: i => root.hide([...root.mine, root.others[i].id], root.others[i].id)
                }
            }
        }
    }
    Column {
        width: parent.width
        spacing: Spec.labelGap

        SmallLabel { text: "what is remembered" }
        Group {
            width: parent.width

            SettingRow {
                title: "what you opened"
                text: root.remembered === 0 ? "nothing yet" : `${root.remembered} apps and files, for the recent ones and the order`

                HoldButton {
                    text: "forget"
                    visible: root.remembered > 0
                    onConfirmed: Launcher.Memory.clear()
                }
            }
            SettingRow {
                title: "what you copied"
                text: !Launcher.Copies.available ? Launcher.Copies.why : Launcher.Copies.loose === 0 ? "nothing yet" : `${Launcher.Copies.loose} copies; the pinned stay`

                HoldButton {
                    text: "clear"
                    visible: Launcher.Copies.loose > 0
                    onConfirmed: Launcher.Copies.clear()
                }
            }
        }
    }
}
