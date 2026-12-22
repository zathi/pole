pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.services

// The installed apps, and which windows belong to them.
Singleton {
    id: root

    readonly property var all: DesktopEntries.applications.values.filter(a => !a.noDisplay)

    // desktop ids of the default browser and file manager, "" when there is none
    property string browser
    property string files
    readonly property var terminal: all.find(a => a.categories.includes("TerminalEmulator")) ?? null

    readonly property var pinned: {
        const chosen = Options.pinned.length > 0 ? Options.pinned.map(find)
            : [find(browser) ?? all.find(a => a.categories.includes("WebBrowser")), terminal,
                find(files) ?? all.find(a => a.categories.includes("FileManager"))];
        return chosen.filter((a, i) => a && chosen.indexOf(a) === i).slice(0, Spec.pins);
    }

    function find(id: string): var {
        return all.find(a => a.id === id) ?? null;
    }

    // the app a window belongs to, or null
    function of(window: var): var {
        const id = (window.app_id ?? "").toLowerCase();
        if (id === "")
            return null;
        return all.find(a => a.id.toLowerCase() === id || a.startupClass.toLowerCase() === id)
            ?? DesktopEntries.heuristicLookup(window.app_id);
    }
    // its windows, the last used first
    function windowsOf(app: var): var {
        const used = w => (w.focus_timestamp?.secs ?? 0) + (w.focus_timestamp?.nanos ?? 0) / 1e9;
        return Object.values(Niri.windows).filter(w => of(w)?.id === app.id).sort((a, b) => used(b) - used(a));
    }

    // Niri starts it, so it does not close with Pole
    function launch(app: var): void {
        let command = [...app.command];
        if (app.runInTerminal && terminal)
            command = [...terminal.command, "-e", ...command];
        if (app.workingDirectory)
            command = ["env", "-C", app.workingDirectory, ...command];
        start(command);
    }
    function start(command: var): void {
        if (Niri.available)
            Niri.act({ Spawn: { command } });
        else
            Quickshell.execDetached(command);
    }

    Process {
        command: ["sh", "-c", "xdg-mime query default x-scheme-handler/https; echo; xdg-mime query default inode/directory"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                const ids = text.split("\n").map(l => l.trim().replace(/\.desktop$/, "")).filter(l => l !== "");
                root.browser = ids[0] ?? "";
                root.files = ids[1] ?? "";
            }
        }
    }
}
