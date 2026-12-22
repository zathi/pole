pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire

// Who is watching the screen. Niri only says that a stream runs; the app behind
// it comes from PipeWire. An OBS that is open but neither records nor streams is
// not live, and OBS says which in its log. When in doubt a stream is live.
Singleton {
    id: root

    readonly property bool available: Niri.available
    readonly property string why: Niri.why

    // sessions Pole opened itself, to draw its own previews: nobody is watching
    property var own: []

    // the running streams, as niri sends them, plus { app, live }
    readonly property var list: Niri.casts.filter(c => c.is_active && !own.includes(c.session_id)).map(c => {
        const app = watcher(c);
        return Object.assign({}, c, { app: name(app), live: !isObs(app) || obs !== "idle" });
    })
    // something is recording or sharing the screen
    readonly property bool live: list.some(c => c.live)

    readonly property bool obsWatches: Niri.casts.some(c => c.is_active && isObs(watcher(c)))
    property bool recording: false
    property bool streaming: false
    property bool logRead: false
    property bool logLost: false
    // "idle" also while its log is being opened, so that opening OBS does not flash
    readonly property string obs: logLost ? "unknown" : logRead && (recording || streaming) ? "live" : "idle"

    // the node that takes a stream, or null
    function watcher(cast: var): PwNode {
        return Pipewire.linkGroups.values.find(g => g.source && g.source.id === cast.pw_node_id)?.target ?? null;
    }
    function name(node: PwNode): string {
        return node?.properties["application.name"] || node?.description || node?.name || "";
    }
    function isObs(node: PwNode): bool {
        return node !== null && [node.name, node.description, node.properties["application.name"],
            node.properties["media.name"]].some(text => /^obs\b/i.test(text ?? ""));
    }

    function read(line: string): void {
        logRead = true;
        const said = line.match(/==== (Recording|Streaming) (Start|Stop) =/);
        if (said?.[1] === "Recording")
            recording = said[2] === "Start";
        else if (said)
            streaming = said[2] === "Start";
    }

    onObsWatchesChanged: {
        recording = streaming = logRead = logLost = false;
        tail.running = false;
        if (obsWatches)
            newest.running = true;
    }

    readonly property string logs: (Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config")
        + "/obs-studio/logs"

    // OBS starts a log each time it opens
    Tied {
        id: newest
        program: ["ls", "-t", root.logs]
        stdout: StdioCollector {
            onStreamFinished: {
                const file = text.split("\n")[0];
                if (!file) {
                    root.logLost = true;
                    return;
                }
                tail.program = ["tail", "-n", "+1", "-f", `${root.logs}/${file}`];
                tail.running = root.obsWatches;
            }
        }
    }
    Tied {
        id: tail
        stdout: SplitParser {
            onRead: line => root.read(line)
        }
        onExited: if (root.obsWatches) root.logLost = true
    }

    PwObjectTracker {
        objects: Niri.casts.filter(c => c.is_active).map(c => root.watcher(c)).filter(n => n)
    }
}
