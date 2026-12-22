pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.greeter

// The desktops installed here. The one the account used last comes first, then niri.
Singleton {
    id: root

    property var list: [] // { id, name, command, desktop }
    property bool looked: false
    property string chosen // by hand, for this login only
    readonly property var current: list.find(s => s.id === chosen) ?? list.find(s => s.id === Kept.sessions[Accounts.current])
        ?? list.find(s => s.id === "niri") ?? list[0] ?? null

    function next(): void {
        if (list.length > 0)
            chosen = list[(list.indexOf(current) + 1) % list.length].id;
    }

    // one .desktop file; null when it is not to be shown
    function read(id: string, text: string): var {
        const main = text.split(/^\[/m).find(part => part.startsWith("Desktop Entry]")) ?? "";
        const of = key => main.match(new RegExp(`^${key}\\s*=\\s*(.*)$`, "m"))?.[1].trim() ?? "";
        const command = (of("Exec").match(/"(?:\\.|[^"\\])*"|\S+/g) ?? [])
            .map(word => word.startsWith('"') ? word.slice(1, -1).replace(/\\(.)/g, "$1") : word)
            .filter(word => !/^%[a-zA-Z]$/.test(word));
        if (command.length === 0 || of("Hidden") === "true" || of("NoDisplay") === "true")
            return null;
        return { id, name: of("Name") || id, command, desktop: of("DesktopNames").replace(/;$/, "").replace(/;/g, ":") };
    }

    Process {
        running: true
        // each file after its name, between NULs; the first folder that has it wins
        command: ["sh", "-c", `IFS=:; for d in $1; do for f in "$d"/*.desktop; do
            [ -r "$f" ] && { printf '%s\\0' "$f"; cat "$f"; printf '\\0'; }; done; done; true`, "sh", Options.sessions]
        stdout: StdioCollector {
            onStreamFinished: {
                const parts = text.split("\0"), found = [];
                for (let i = 0; i + 1 < parts.length; i += 2) {
                    const id = parts[i].slice(parts[i].lastIndexOf("/") + 1, -".desktop".length);
                    const session = found.some(s => s.id === id) ? null : root.read(id, parts[i + 1]);
                    if (session)
                        found.push(session);
                }
                root.list = found;
                root.looked = true;
            }
        }
    }
}
