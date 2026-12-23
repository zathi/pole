pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.settings

// Which app opens what: read from the desktop's own files, never written. What is
// chosen here becomes lines to copy.
Singleton {
    id: root

    // the first type speaks for the rest
    readonly property var kinds: [
        { name: "Web pages", types: ["x-scheme-handler/https", "x-scheme-handler/http", "text/html"] },
        { name: "Mail", types: ["x-scheme-handler/mailto"] },
        { name: "Folders", types: ["inode/directory"] },
        { name: "Text", types: ["text/plain"] },
        { name: "PDF", types: ["application/pdf"] },
        { name: "Images", types: ["image/png", "image/jpeg", "image/webp", "image/gif"] },
        { name: "Video", types: ["video/mp4", "video/x-matroska", "video/webm"] },
        { name: "Music", types: ["audio/mpeg", "audio/flac", "audio/ogg"] }
    ]
    property var now: ({}) // { type: desktop id }
    property var able: ({}) // { type: [desktop ids] }
    property bool ready: false
    property var chosen: ({}) // { kind: desktop id }

    function nameOf(id: string): string {
        return DesktopEntries.byId(id)?.name ?? id;
    }
    function current(kind: var): string {
        return now[kind.types[0]] ?? "";
    }
    // those that say they open it, the one in use included
    function apps(kind: var): var {
        return [...new Set([current(kind), ...(able[kind.types[0]] ?? [])])]
            .filter(id => id !== "" && DesktopEntries.byId(id)).sort((a, b) => nameOf(a).localeCompare(nameOf(b)));
    }
    function choose(kind: var, id: string): void {
        const next = Object.assign({}, chosen);
        delete next[kind.name];
        if (id !== current(kind))
            next[kind.name] = id;
        chosen = next;
    }
    // each type its app can open, and always the first
    readonly property var pairs: [].concat(...kinds.filter(k => chosen[k.name]).map(k =>
        k.types.filter((t, i) => i === 0 || (able[t] ?? []).includes(chosen[k.name])).map(t => [t, chosen[k.name] + ".desktop"])))
    readonly property string lines: pairs.length === 0 ? ""
        : NiriFile.nix ? pairs.map(([type, app]) => `xdg.mimeApps.defaultApplications.${JSON.stringify(type)} = [ ${JSON.stringify(app)} ];`).join("\n")
        : pairs.map(([type, app]) => `${type}=${app}`).join("\n")

    function refresh(): void {
        ask.running = true;
    }
    Process {
        id: ask
        command: ["sh", "-c", `for type; do echo "now $type $(xdg-mime query default "$type")" & done; wait
            IFS=:; for folder in \${XDG_DATA_HOME:-$HOME/.local/share} $XDG_DATA_DIRS; do
                [ -r "$folder/applications/mimeinfo.cache" ] && sed -n 's/^\\([^=[]*\\)=/able \\1 /p' "$folder/applications/mimeinfo.cache"
            done; true`, "sh", ...[].concat(...root.kinds.map(k => k.types))]
        stdout: StdioCollector {
            onStreamFinished: {
                const now = {}, able = {};
                for (const line of text.split("\n")) {
                    const words = line.split(" ");
                    const [what, type] = words;
                    const ids = (words[2] ?? "").split(";").filter(a => a !== "").map(a => a.replace(/\.desktop$/, ""));
                    if (what === "now")
                        now[type] = ids[0] ?? "";
                    else if (what === "able" && root.kinds.some(k => k.types.includes(type)))
                        able[type] = [...(able[type] ?? []), ...ids];
                }
                root.now = now;
                root.able = able;
                root.ready = true;
            }
        }
    }
}
