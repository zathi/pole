pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.services
import qs.pills

// What the dock shows: the pinned apps, then the others that are open, in the
// order they opened.
Singleton {
    id: root

    readonly property var all: {
        const found = {};
        const put = (key, entry) => {
            if (!found[key])
                found[key] = { key, entry, name: entry?.name || key, windows: [], focused: false };
            return found[key];
        };
        for (const entry of pinned)
            put(entry.id, entry);
        for (const w of Object.values(Niri.windows).sort((a, b) => a.id - b.id)) {
            const id = w.app_id || "window";
            const entry = installed.length > 0 ? DesktopEntries.heuristicLookup(id) : null;
            const app = put(entry?.id ?? id, entry);
            app.windows.push(w.id);
            app.focused = app.focused || w.is_focused;
        }
        return found;
    }
    readonly property var keys: Object.keys(all)

    readonly property var installed: [...DesktopEntries.applications.values].sort((a, b) => a.id.localeCompare(b.id))
    readonly property var pinned: {
        const own = Options.dock.map(id => installed.find(e => e.id === id)).filter(e => e);
        if (own.length > 0)
            return own;
        const usual = [handler("x-scheme-handler/https", "WebBrowser"), terminal,
            handler("inode/directory", "FileManager")];
        return usual.filter((e, i) => e && usual.indexOf(e) === i);
    }
    readonly property var terminal: installed.find(e => e.command[0]?.split("/").pop() === Quickshell.env("TERMINAL"))
        ?? installed.find(e => e.categories.includes("TerminalEmulator"))

    // the app chosen for a kind of file or link, or the first one that can
    function handler(kind: string, category: string): var {
        const section = defaults.text().split(/^\[/m).find(s => s.startsWith("Default Applications]")) ?? "";
        const line = section.split("\n").find(l => l.startsWith(kind + "=")) ?? "";
        const ids = line.slice(kind.length + 1).split(";").map(id => id.trim().replace(/\.desktop$/, ""));
        return ids.map(id => installed.find(e => e.id === id)).find(e => e)
            ?? installed.find(e => !e.noDisplay && e.categories.includes(category));
    }

    property var recent: [] // windows, the last focused first

    // open it, go to its last window, or to its next one when it is already here
    function press(key: string): void {
        const app = all[key];
        if (!app)
            return;
        if (app.windows.length === 0)
            open(app.entry);
        else if (app.focused)
            Niri.focusWindow(app.windows[(app.windows.indexOf(Niri.focusedWindow.id) + 1) % app.windows.length]);
        else
            Niri.focusWindow(recent.find(id => app.windows.includes(id)) ?? app.windows[0]);
    }
    // niri starts it, so it does not end with Pole
    function open(entry: DesktopEntry): void {
        if (Niri.available)
            Niri.act({ Spawn: { command: [...entry.command] } });
        else
            entry.execute();
    }

    Connections {
        target: Niri
        function onFocusedWindowChanged(): void {
            const id = Niri.focusedWindow?.id;
            if (id !== undefined && root.recent[0] !== id)
                root.recent = [id, ...root.recent.filter(r => r !== id && Niri.windows[r])];
        }
    }
    FileView {
        id: defaults
        path: (Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config") + "/mimeapps.list"
        blockLoading: true
        printErrors: false
        watchChanges: true
        onFileChanged: reload()
    }
}
