import QtQuick
import Quickshell
import qs
import qs.kit
import qs.services
import qs.settings

// The apps with a notification waiting, and the ones you already chose for.
Column {
    id: root

    readonly property var apps: [...new Set([
        ...Notifications.list.filter(n => !n.transient).map(n => n.desktopEntry || n.appName),
        ...Draft.base.quietApps, ...Draft.base.mutedApps
    ])].filter(app => app !== "").sort((a, b) => Pages.nameOf(a).localeCompare(Pages.nameOf(b)))

    function choose(app: string, to: int): void {
        const without = list => list.filter(a => a !== app);
        Draft.put({
            quietApps: [...without(Draft.base.quietApps), ...(to === 1 ? [app] : [])],
            mutedApps: [...without(Draft.base.mutedApps), ...(to === 2 ? [app] : [])]
        });
        Draft.show("quietApps", app);
    }

    spacing: Spec.labelGap

    SmallLabel { text: "apps" }
    Group {
        width: parent.width

        SettingRow {
            title: "no apps yet"
            text: "an app shows up here while one of its notifications waits"
            visible: root.apps.length === 0
        }
        Repeater {
            model: root.apps
            visible: false // the group counts its visible rows

            SettingRow {
                id: row

                required property string modelData
                readonly property int at: Draft.base.mutedApps.includes(modelData) ? 2 : Draft.base.quietApps.includes(modelData) ? 1 : 0

                title: Pages.nameOf(modelData)
                text: ["shows on the island, then waits in the list", "goes straight to the list", "not shown, and not kept"][at]
                changed: at !== 0

                Segmented {
                    model: ["island", "quiet", "off"]
                    current: row.at
                    Accessible.name: row.title
                    onChosen: i => root.choose(row.modelData, i)
                }
            }
        }
    }
}
