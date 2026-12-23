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
    // on one screen: all of them, the pinned and what is open there, or only the pinned
    function on(output: string, which: string): var {
        const here = id => Niri.workspaces.find(w => w.id === Niri.windows[id]?.workspace_id)?.output === output;
        return Object.keys(all).filter(key => which === "all" || isPinned(key) || which === "screen" && all[key].windows.some(here));
    }

    readonly property var installed: [...DesktopEntries.applications.values].sort((a, b) => a.id.localeCompare(b.id))
    readonly property var pinned: {
        if (Pins.dock)
            return Pins.dock.map(id => installed.find(e => e.id === id)).filter(e => e);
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
    function open(entry: DesktopEntry): void {
        if (Niri.available)
            start(entry.command);
        else
            entry.execute();
    }
    // niri starts it, so it does not end with Pole
    function start(command: var): void {
        Niri.act({ Spawn: { command: [...command] } });
    }
    function close(id: int): void {
        Niri.act({ CloseWindow: { id } });
    }
    // to another workspace, and the last one you used there gets the focus
    function bring(windows: var, workspace: int): void {
        for (const id of windows)
            Niri.act({ MoveWindowToWorkspace: { window_id: id, reference: { Id: workspace }, focus: false } });
        Niri.focusWindow(recent.find(id => windows.includes(id)) ?? windows[0]);
    }

    function isPinned(key: string): bool {
        return pinned.some(e => e.id === key);
    }
    function pin(key: string): void {
        Pins.saveDock([...pinned.map(e => e.id), key]);
    }
    function unpin(key: string): void {
        Pins.saveDock(pinned.map(e => e.id).filter(id => id !== key));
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
