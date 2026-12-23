import QtQuick
import Quickshell
import Quickshell.Io
import qs
import qs.kit
import qs.config
import qs.launcher as Launcher
import qs.settings

// Where the web is searched, which app opens what, and what opens at login.
Column {
    id: root

    readonly property var engines: [
        ["duckduckgo", "https://duckduckgo.com/?q="],
        ["google", "https://www.google.com/search?q="],
        ["startpage", "https://www.startpage.com/sp/search?query="],
        ["brave", "https://search.brave.com/search?q="],
        ["kagi", "https://kagi.com/search?q="]
    ]
    property bool typing: false // "another" is picked and has no address yet
    readonly property int engine: typing ? engines.length : (engines.findIndex(e => e[1] === Draft.base.webSearch) + 1 || engines.length + 1) - 1

    readonly property var mine: Draft.base.openAtLogin
    readonly property var others: Launcher.Apps.all.filter(a => !mine.includes(a.id)).sort((a, b) => a.name.localeCompare(b.name))
    property var elsewhere: [] // { name, from }: what niri or the desktop opens

    function nameOf(id: string): string {
        return DesktopEntries.byId(id)?.name ?? id;
    }
    function move(id: string, by: int): void {
        const next = mine.filter(a => a !== id);
        next.splice(mine.indexOf(id) + by, 0, id);
        open(next);
    }
    function open(ids: var): void {
        Draft.put({ openAtLogin: ids });
        Draft.show("openAtLogin", "");
    }

    spacing: Spec.gap
    Component.onCompleted: {
        NiriFile.refresh();
        Defaults.refresh();
        autostart.running = true;
    }

    // name and file of each entry that is not switched off, yours in the place of the system's
    Process {
        id: autostart
        command: ["sh", "-c", `seen=:; IFS=:; for folder in "\${XDG_CONFIG_HOME:-$HOME/.config}" $XDG_CONFIG_DIRS /etc/xdg; do
            for file in "$folder"/autostart/*.desktop; do
                [ -r "$file" ] || continue
                case $seen in *:"\${file##*/}":*) continue;; esac
                seen=$seen\${file##*/}:
                grep -qi '^Hidden=true\\|^OnlyShowIn=\\|^X-systemd-skip=true' "$file" && ! grep -qi '^OnlyShowIn=.*niri' "$file" && continue
                sed -n 's/^Name=//p;T;q' "$file"
            done
        done; true`]
        stdout: StdioCollector {
            onStreamFinished: root.elsewhere = text.split("\n").filter(l => l !== "").map(name => ({ name, from: "an autostart entry" }))
        }
    }

    Column {
        width: parent.width
        spacing: Spec.labelGap

        SmallLabel { text: "launcher" }
        Group {
            width: parent.width

            SettingRow {
                title: "search the web with"
                text: "when nothing on this computer matches, and only when you ask"
                changed: Draft.changed("webSearch")

                Select {
                    width: Spec.pickWidth
                    model: [...root.engines.map(e => e[0]), "another"]
                    current: root.engine
                    Accessible.name: "search the web with"
                    onChosen: i => {
                        root.typing = i === root.engines.length;
                        if (root.typing) {
                            Qt.callLater(() => address.input.forceActiveFocus(Qt.OtherFocusReason));
                            return;
                        }
                        Draft.put({ webSearch: root.engines[i][1] });
                        Draft.show("webSearch", "");
                    }
                }
            }
            SettingRow {
                title: "its address"
                text: "what you typed goes at the end"
                visible: root.engine === root.engines.length

                Field {
                    id: address
                    readonly property string kept: Draft.base.webSearch
                    mono: true
                    input.Accessible.name: "search address"
                    rule: text => {
                        const typed = text.trim();
                        // the words go right after it, so a bare name of a site is not enough
                        return !/^https?:\/\//.test(typed) ? "start with https://"
                            : typed.split("://").length > 2 ? "there are two addresses here"
                            : /^https?:\/\/([\w-]+\.)*[\w-]+(:\d+)?\/\S*$/.test(typed) ? "" : "add what follows, like /find?q=";
                    }
                    onKeptChanged: text = kept
                    Component.onCompleted: text = kept

                    Connections {
                        target: address.input
                        // the first letter takes the place of the old address, wherever the click was
                        function onActiveFocusChanged(): void {
                            if (address.input.activeFocus)
                                Qt.callLater(address.input.selectAll);
                        }
                        function onEditingFinished(): void {
                            if (!address.verify())
                                return;
                            root.typing = false;
                            Draft.put({ webSearch: address.text.trim() });
                            Draft.show("webSearch", "");
                        }
                    }
                }
            }
        }
    }

    Column {
        width: parent.width
        spacing: Spec.labelGap

        SmallLabel { text: "open at login" }
        Group {
            width: parent.width

            Repeater {
                model: ScriptModel { values: root.mine }
                visible: false // the group counts its visible rows

                SettingRow {
                    id: app

                    required property string modelData
                    readonly property int at: root.mine.indexOf(modelData)
                    readonly property bool there: DesktopEntries.byId(modelData) !== null

                    title: root.nameOf(modelData)
                    text: there ? at === 0 ? "first, once the shell is up" : "" : "it is not installed"
                    error: !there

                    Row {
                        spacing: Livery.spaceControls

                        Button {
                            size: Livery.sizeHeightDense
                            kind: "ghost"
                            text: "earlier"
                            visible: app.at > 0
                            onClicked: root.move(app.modelData, -1)
                        }
                        Button {
                            size: Livery.sizeHeightDense
                            text: "remove"
                            onClicked: root.open(root.mine.filter(a => a !== app.modelData))
                        }
                    }
                }
            }
            SettingRow {
                title: "add an app"
                text: "pole opens it once each time you sign in"

                Select {
                    width: Spec.pickWidth
                    model: root.others.map(a => a.name)
                    current: -1
                    Accessible.name: "add an app"
                    onChosen: i => root.open([...root.mine, root.others[i].id])
                }
            }
        }
    }

    Column {
        width: parent.width
        spacing: Spec.labelGap
        visible: theirs.count > 0

        SmallLabel { text: "opened by others at login" }
        Group {
            width: parent.width

            Repeater {
                id: theirs
                model: [...NiriFile.nodes.filter(n => /^spawn(-sh)?-at-startup$/.test(n.name)).map(n => ({ name: n.args.join(" "), from: "niri's config" })),
                    ...root.elsewhere]
                visible: false // the group counts its visible rows

                SettingRow {
                    required property var modelData
                    title: modelData.name
                    text: "from " + modelData.from
                }
            }
        }
    }

    Column {
        width: parent.width
        spacing: Spec.labelGap

        SmallLabel { text: "default apps" }
        Group {
            width: parent.width

            Repeater {
                model: ScriptModel { values: Defaults.kinds }
                visible: false // the group counts its visible rows

                SettingRow {
                    id: kind

                    required property var modelData
                    readonly property var apps: Defaults.apps(modelData)
                    readonly property string was: Defaults.current(modelData)
                    readonly property string is: Defaults.chosen[modelData.name] ?? was

                    title: modelData.name
                    loading: !Defaults.ready
                    text: loading ? "" : apps.length === 0 ? "no app here opens them" : was === "" ? "nothing is set" : ""
                    changed: is !== was
                    enabled: loading || apps.length > 0

                    Select {
                        width: Spec.pickWidth
                        model: kind.apps.map(id => Defaults.nameOf(id))
                        current: kind.apps.indexOf(kind.is)
                        Accessible.name: kind.title
                        onChosen: i => Defaults.choose(kind.modelData, kind.apps[i])
                    }
                }
            }
        }
    }

    Lines {
        width: parent.width
        label: "for the default apps"
        idle: "a default app you pick above turns into lines here; pole does not change the file they are in"
        text: Defaults.lines
        home: "your home-manager config"
        other: "file"
        file: "[Default Applications]"
        path: "~/.config/mimeapps.list"
        note: "each one takes the place of the line that type has now"
        onStartOver: Defaults.chosen = {}
    }
}
