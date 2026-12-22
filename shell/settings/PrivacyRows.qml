import QtQuick
import Quickshell
import qs
import qs.kit
import qs.config
import qs.services
import qs.settings

// What Pole hides while it hides, and the windows niri keeps out of a shared screen.
Column {
    id: root

    property string query
    readonly property var kinds: [
        { kind: "notifications", title: "notification text", text: "the app still shows, what it says does not" },
        { kind: "clipboard", title: "clipboard previews", text: "in the clipboard history" },
        { kind: "calendar", title: "event titles", text: "on the island and in the calendar" },
        { kind: "networks", title: "network names", text: "in quick settings and in settings" },
        { kind: "music", title: "what plays", text: "the song and who plays it" },
        { kind: "recents", title: "recent apps", text: "in the launcher, before you type" }
    ]
    readonly property var found: kinds.filter(k => query === "" || Pages.has(`${k.title} ${k.text} hide`, query))

    // Pole's own window aside, each app once
    readonly property var apps: [...new Set([
        ...Object.values(Niri.windows).filter(w => w.pid !== Quickshell.processId).map(w => w.app_id ?? ""),
        ...NiriFile.hidden
    ])].filter(a => a !== "").sort((a, b) => nameOf(a).localeCompare(nameOf(b)))
    readonly property var foundApps: apps.filter(a => query === "" || Pages.has(`${nameOf(a)} ${a} window hidden`, query))
    readonly property bool mode: query === "" || Pages.matches("privacyMode", query)
    readonly property bool any: mode || found.length > 0 || foundApps.length > 0

    function nameOf(app: string): string {
        return DesktopEntries.heuristicLookup(app)?.name ?? app;
    }

    spacing: Spec.gap
    Component.onCompleted: NiriFile.refresh()

    Group {
        width: parent.width
        visible: root.mode

        Setting { name: "privacyMode" }
    }
    Column {
        width: parent.width
        spacing: Spec.labelGap
        visible: root.found.length > 0

        SmallLabel { text: "what it hides in pole" }
        Group {
            width: parent.width

            Repeater {
                model: ScriptModel { values: root.found }
                visible: false // the group counts its visible rows

                SettingRow {
                    id: kind

                    required property var modelData
                    readonly property bool on: Config.now.hides.includes(modelData.kind)

                    title: modelData.title
                    text: modelData.text
                    changed: !on

                    Toggle {
                        on: kind.on
                        Accessible.name: kind.title
                        // in the order of the defaults, so that all of them is the default
                        onToggled: on => Config.put({ hides: Config.all.hides.is.filter(k =>
                            k === kind.modelData.kind ? on : Config.base.hides.includes(k)) })
                    }
                }
            }
        }
    }

    Column {
        width: parent.width
        spacing: Spec.labelGap
        visible: root.query === "" || root.foundApps.length > 0

        SmallLabel { text: "windows others do not see" }
        Group {
            width: parent.width

            SettingRow {
                title: "no windows open"
                text: "an app shows up here while it has a window"
                visible: root.apps.length === 0
            }
            Repeater {
                model: ScriptModel { values: root.foundApps }
                visible: false // the group counts its visible rows

                SettingRow {
                    id: row

                    required property string modelData
                    readonly property bool already: NiriFile.blocked(modelData)
                    readonly property bool picked: NiriFile.hidden.includes(modelData)

                    title: root.nameOf(modelData)
                    text: already ? "niri's config hides it already" : picked ? "black in what others see, once you use the lines below" : modelData
                    changed: picked
                    enabled: !already

                    Toggle {
                        on: row.already || row.picked
                        Accessible.name: row.title
                        onToggled: on => NiriFile.hide(row.modelData, on)
                    }
                }
            }
        }
    }

    Lines {
        width: parent.width
        visible: root.query === ""
        lines: NiriFile.blockLines
        home: "_children of wayland.windowManager.niri.settings, after the window rules there"
        file: "the end"
        note: NiriFile.why !== "" ? `niri's config cannot be read, so it may hide some already: ${NiriFile.why}` : ""
        onStartOver: NiriFile.hidden = []
    }
}
