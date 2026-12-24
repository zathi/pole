pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Finds files by name in the home folder, with fd. Hidden files and what a
// .gitignore leaves out are not looked at.
Singleton {
    id: root

    property string query
    property bool available: false
    readonly property string why: available ? "" : "File search needs fd"
    readonly property bool looking: wait.running || finder.running
    // paths; a folder ends in "/". While it looks again they are the last ones, so that
    // what still fits stays listed: whoever shows them leaves out the rest
    property var found: []

    readonly property string home: Quickshell.env("HOME")

    function short(path: string): string {
        return path.startsWith(home + "/") ? "~" + path.slice(home.length) : path;
    }
    function nameOf(path: string): string {
        return path.replace(/\/$/, "").split("/").pop();
    }
    function folderOf(path: string): string {
        return short(path.replace(/\/$/, "").split("/").slice(0, -1).join("/")) || "/";
    }

    onQueryChanged: {
        finder.running = false;
        if (available && query.length >= Spec.fileLetters) {
            wait.restart();
        } else {
            wait.stop();
            found = [];
        }
    }

    Timer {
        id: wait
        interval: Spec.fileWait
        onTriggered: finder.running = true
    }
    Process {
        id: finder
        command: ["fd", "--color=never", "--ignore-case", "--fixed-strings", "--absolute-path",
            "--max-results", String(Spec.filesFound), "--", root.query, root.home]
        stdout: StdioCollector {
            onStreamFinished: if (finder.wanted === root.query) root.found = text.split("\n").filter(l => l !== "")
        }
        property string wanted
        onStarted: wanted = root.query
    }
    Process {
        command: ["sh", "-c", "command -v fd"]
        running: true
        onExited: code => root.available = code === 0
    }
}
