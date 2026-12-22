pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.services

// The words of the current track, from an .lrc file beside it.
Singleton {
    id: root

    property var lines: [] // { at: seconds, text }
    readonly property bool available: lines.length > 0
    readonly property int current: {
        let i = -1;
        while (i + 1 < lines.length && lines[i + 1].at <= Players.position)
            i++;
        return i;
    }
    readonly property string track: String(Players.current?.metadata["xesam:url"] ?? "")

    onTrackChanged: lines = []

    FileView {
        path: root.track.startsWith("file://")
            ? decodeURIComponent(root.track.slice(7)).replace(/\.[^./]+$/, ".lrc") : ""
        printErrors: false
        onLoaded: {
            const found = [];
            for (const line of text().split("\n")) {
                const words = line.replace(/\[[^\]]*\]/g, "").trim();
                const times = /\[(\d+):(\d+(?:\.\d+)?)\]/g;
                for (let m = times.exec(line); m; m = times.exec(line))
                    found.push({ at: m[1] * 60 + Number(m[2]), text: words });
            }
            root.lines = found.sort((a, b) => a.at - b.at);
        }
        onLoadFailed: root.lines = []
    }
}
