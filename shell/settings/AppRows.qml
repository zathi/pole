import QtQuick
import Quickshell
import qs
import qs.kit
import qs.config
import qs.services
import qs.settings

// The apps with a notification waiting, and the ones you already chose for.
Column {
    id: root

    property string query
    readonly property var apps: [...new Set([
        ...Notifications.list.filter(n => !n.transient).map(n => n.desktopEntry || n.appName),
        ...Config.now.quietApps, ...Config.now.mutedApps
    ])].filter(app => app !== "").sort((a, b) => nameOf(a).localeCompare(nameOf(b)))
    readonly property var found: apps.filter(app => query === "" || Pages.has(nameOf(app) + " apps island quiet off", query))
    readonly property bool any: query === "" || found.length > 0

    function nameOf(app: string): string {
        return DesktopEntries.byId(app)?.name ?? app;
    }
    function choose(app: string, to: int): void {
        const without = list => list.filter(a => a !== app);
        Config.put({
            quietApps: [...without(Config.now.quietApps), ...(to === 1 ? [app] : [])],
            mutedApps: [...without(Config.now.mutedApps), ...(to === 2 ? [app] : [])]
        });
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
            model: root.found
            visible: false // the group counts its visible rows

            SettingRow {
                id: row

                required property string modelData
                readonly property int at: Config.now.mutedApps.includes(modelData) ? 2 : Config.now.quietApps.includes(modelData) ? 1 : 0

                title: root.nameOf(modelData)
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
