pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// What was opened from the launcher, how often and when. Only on this computer.
Singleton {
    id: root

    readonly property string folder:
        (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/pole"
    readonly property int keeps: 200
    property var picks: ({}) // by key, "app:<id>" or "file:<path>": { count, at }

    // the latest first
    readonly property var recent: Object.keys(picks).sort((a, b) => picks[b].at - picks[a].at)

    function count(key: string): int {
        return picks[key]?.count ?? 0;
    }
    function add(key: string): void {
        const next = Object.assign({}, picks, { [key]: { count: count(key) + 1, at: Date.now() } });
        for (const old of Object.keys(next).sort((a, b) => next[b].at - next[a].at).slice(keeps))
            delete next[old];
        picks = next;
        store.setText(JSON.stringify(next));
    }

    function clear(): void {
        picks = {};
        store.setText("{}");
    }

    FileView {
        id: store
        path: root.folder + "/launcher.json"
        printErrors: false
        onLoaded: {
            try {
                root.picks = JSON.parse(text());
            } catch (e) {
                console.warn("launcher: its memory could not be read, starting empty");
            }
        }
    }
}
