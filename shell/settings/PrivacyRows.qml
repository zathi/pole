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

    readonly property var kinds: [
        { kind: "notifications", title: "Notification text", text: "The app still shows, what it says does not" },
        { kind: "clipboard", title: "Clipboard previews", text: "In the clipboard history" },
        { kind: "calendar", title: "Event titles", text: "On the island and in the calendar" },
        { kind: "networks", title: "Network names", text: "In quick settings and in settings" },
        { kind: "music", title: "What plays", text: "The song and who plays it" },
        { kind: "recents", title: "Recent apps", text: "In the launcher, before you type" }
    ]

    // Pole's own window aside, each app once
    readonly property var apps: [...new Set([
        ...Object.values(Niri.windows).filter(w => w.pid !== Quickshell.processId).map(w => w.app_id ?? ""),
        ...NiriFile.hidden
    ])].filter(a => a !== "").sort((a, b) => nameOf(a).localeCompare(nameOf(b)))

    function nameOf(app: string): string {
        return DesktopEntries.heuristicLookup(app)?.name ?? app;
    }

    spacing: Spec.gap
    Component.onCompleted: NiriFile.refresh()

    Group {
        width: parent.width

        Setting { name: "privacyMode" }
    }
    Column {
        width: parent.width
        spacing: Spec.labelGap

        SmallLabel { text: "What it hides in Pole" }
        Group {
            width: parent.width

            Repeater {
                model: ScriptModel { values: root.kinds }
                visible: false // the group counts its visible rows

                SettingRow {
                    id: kind

                    required property var modelData
                    readonly property bool on: Draft.base.hides.includes(modelData.kind)

                    title: modelData.title
                    text: modelData.text
                    changed: !on

                    Toggle {
                        on: kind.on
                        Accessible.name: kind.title
                        // in the order of the defaults, so that all of them is the default
                        onToggled: on => Draft.put({ hides: Config.all.hides.is.filter(k =>
                            k === kind.modelData.kind ? on : Draft.base.hides.includes(k)) })
                    }
                }
            }
        }
    }

    Column {
        width: parent.width
        spacing: Spec.labelGap

        SmallLabel { text: "Windows others do not see" }
        Group {
            width: parent.width

            SettingRow {
                title: "No windows open"
                text: "An app shows up here while it has a window"
                visible: root.apps.length === 0
            }
            Repeater {
                model: ScriptModel { values: root.apps }
                visible: false // the group counts its visible rows

                SettingRow {
                    id: row

                    required property string modelData
                    readonly property bool already: NiriFile.blocked(modelData)
                    readonly property bool picked: NiriFile.hidden.includes(modelData)

                    title: root.nameOf(modelData)
                    text: already ? "niri's config hides it already" : picked ? "Black in what others see, once you use the lines below" : modelData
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
        lines: NiriFile.blockLines
        home: "_children of wayland.windowManager.niri.settings, after the window rules there"
        file: "the end"
        note: NiriFile.why !== "" ? `niri's config cannot be read, so it may hide some already: ${NiriFile.why}` : ""
        onStartOver: NiriFile.hidden = []
    }
}
