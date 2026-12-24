import QtQuick
import Quickshell
import qs
import qs.kit
import qs.launcher as Launcher
import qs.settings

// What the search looks in, the apps it does not show, and what is remembered.
Cards {
    id: root

    readonly property var mine: Draft.base.hiddenApps
    readonly property var others: DesktopEntries.applications.values.filter(a => !a.noDisplay && !mine.includes(a.id)).sort((a, b) => a.name.localeCompare(b.name))
    readonly property int remembered: Object.keys(Launcher.Memory.picks).length

    function hide(ids: var, about: string): void {
        Draft.put({ hiddenApps: ids });
        Draft.show("hiddenApps", about);
    }

    Picker {
        lying: width < LauncherSpec.lying ? LauncherSpec.thumbWide : 0
        tall: lying > 0 ? LauncherSpec.thumbLying : LauncherSpec.thumb
        name: "launcherLook"
        model: [["current", "Everything together, as it is today"], ["tiles", "Separate pieces, like the panel"]]
            .map(([value, text]) => ({ value, title: Pages.shown("launcherLook", value), text }))

        picture: Rectangle {
            id: small

            property var entry: ({ value: "current" })
            color: Ink.shell.bgGround

            LauncherSketch {
                anchors.centerIn: parent
                layout: small.entry.value
                bars: true
                grown: Draft.grows(small.QsWindow.window?.screen?.name ?? "")
                k: Math.min(plan.thumb, (small.width - 2 * LauncherSpec.thumbIn) / plan.size[0], (small.height - 2 * LauncherSpec.thumbIn) / plan.size[1])
            }
        }
    }
    Parts {
        at: "left"
        name: "searchOff"
        label: "What the search looks in"
        parts: [["files", "Files", "Off, / still finds them"], ["windows", "Open windows", "Off, @ still finds them"],
            ["settings", "Volume, brightness and other switches", ""], ["calculator", "Calculator", "What starts with ="]]
    }
    Card {
        at: "right"
        label: "Apps the search does not show"

        Repeater {
            model: ScriptModel { values: root.mine }
            visible: false // the group counts its visible rows

            SettingRow {
                id: app

                required property string modelData
                title: Pages.nameOf(modelData)

                Button {
                    size: Livery.sizeHeightDense
                    text: "Show again"
                    onClicked: root.hide(root.mine.filter(a => a !== app.modelData), app.modelData)
                }
            }
        }
        SettingRow {
            title: "Hide an app"
            text: "It can still be pinned and opened by others"

            Select {
                width: Spec.pickWidth
                model: root.others.map(a => a.name)
                current: -1
                Accessible.name: "Hide an app"
                onChosen: i => root.hide([...root.mine, root.others[i].id], root.others[i].id)
            }
        }
    }
    Card {
        at: "left"
        label: "What is remembered"

        SettingRow {
            title: "What you opened"
            text: root.remembered === 0 ? "Nothing yet" : `${root.remembered} apps and files, for the recent ones and the order`

            HoldButton {
                text: "Forget"
                visible: root.remembered > 0
                onConfirmed: Launcher.Memory.clear()
            }
        }
        SettingRow {
            title: "What you copied"
            text: !Launcher.Copies.available ? Launcher.Copies.why : Launcher.Copies.loose === 0 ? "Nothing yet" : `${Launcher.Copies.loose} copies; the pinned stay`

            HoldButton {
                text: "Clear"
                visible: Launcher.Copies.loose > 0
                onConfirmed: Launcher.Copies.clear()
            }
        }
    }
}
