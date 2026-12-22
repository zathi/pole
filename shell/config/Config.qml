pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Everything you can choose about Pole, in ~/.config/pole/settings.json. The file
// holds only what differs from the defaults here, and an edit by hand applies at
// once. A surface reads Config.now.<name>; only Settings calls set().
Singleton {
    id: root

    // is: the default. of: the only values it takes. A name never changes its
    // meaning: files out there have it.
    readonly property var all: ({
        // appearance
        theme: { is: "dark", of: ["dark", "light", "high-contrast", "oled"] },
        wallpaperFolder: { is: Quickshell.env("HOME") + "/Pictures/wallpapers" },

        // motion
        reduceMotion: { is: false },
        followPowerSaver: { is: true },

        // island and bar
        islandShape: { is: "auto", of: ["auto", "island", "notch"] },
        topStrip: { is: "reserve", of: ["reserve", "auto"] },
        topReturns: { is: "over", of: ["over", "push"] },
        bottomPills: { is: "reserve", of: ["reserve", "auto", "off"] },
        showIdentity: { is: false },
        closeAfter: { is: 5, of: [3, 5, 8] }, // seconds
        breakReminder: { is: 2, of: [0, 1, 2] }, // hours of use; 0 is off
        games: { is: [] }, // app ids

        // calendar
        calendars: { is: [`${Quickshell.env("XDG_DATA_HOME") || Quickshell.env("HOME") + "/.local/share"}/pole/calendars`] },
        addresses: { is: [] }, // yours: an invite comes from someone else

        // notifications, by desktop entry or else by the name the app gives
        quietApps: { is: [] }, // kept in the list, never on the island
        mutedApps: { is: [] }, // not shown and not kept

        // launcher
        webSearch: { is: "https://duckduckgo.com/?q=" }, // the words go at the end

        // standby and lock
        standby: { is: true },
        standbyAfter: { is: 5, of: [2, 5, 10] }, // minutes
        lockByItself: { is: false }, // off until you turn it on
        lockAfter: { is: 10, of: [0, 5, 10, 15, 30] }, // minutes; 0 is never
        lockOnSuspend: { is: true },
        lockMedia: { is: true },
        lockCount: { is: true }
    })

    property var saved: ({}) // what the file says, names this version does not know included
    readonly property var now: {
        const values = {};
        for (const name in all)
            values[name] = fits(name, saved[name]) ? saved[name] : all[name].is;
        return values;
    }

    readonly property string path:
        (Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config") + "/pole/settings.json"
    property bool broken: false // the file is there and makes no sense: it is not written over
    property bool unsaved: false // the last change did not reach the disk
    property string written: "" // the file as it was last read or written

    function same(a: var, b: var): bool {
        return JSON.stringify(a) === JSON.stringify(b);
    }
    // the right kind of value, and one of those it takes
    function fits(name: string, value: var): bool {
        const { is, of } = all[name] ?? {};
        if (is === undefined || value === undefined || value === null)
            return false;
        if (Array.isArray(is))
            return Array.isArray(value) && value.every(v => typeof v === "string");
        return typeof value === typeof is && (!of || of.includes(value));
    }
    function changed(name: string): bool {
        return !same(now[name], all[name].is);
    }

    function set(name: string, value: var): void {
        if (!fits(name, value)) {
            console.warn(`settings: ${name} cannot be`, JSON.stringify(value));
            return;
        }
        put({ [name]: value });
    }
    // several at once, for an undo: { name: value }
    function put(values: var): void {
        const next = Object.assign({}, saved, values);
        for (const name in values)
            if (same(values[name], all[name].is))
                delete next[name];
        saved = next;
        write();
    }
    function reset(names: var): void {
        const values = {};
        for (const name of names)
            values[name] = all[name].is;
        put(values);
    }
    // the way out of a broken file
    function startOver(): void {
        broken = false;
        saved = {};
        write();
    }

    function write(): void {
        if (broken)
            return;
        written = JSON.stringify(saved, null, 2) + "\n";
        file.setText(written);
    }
    function read(text: string): void {
        if (text === written && !broken)
            return;
        try {
            const kept = JSON.parse(text);
            if (!kept || typeof kept !== "object" || Array.isArray(kept))
                throw new Error("it is not a list of names and values");
            written = text;
            broken = false;
            saved = kept;
        } catch (error) {
            broken = true; // what was read before stays
            console.warn("settings.json cannot be read:", error);
        }
    }

    FileView {
        id: file
        path: root.path
        blockLoading: true // the first frame depends on it
        atomicWrites: true
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.read(text())
        onLoadFailed: error => {
            // no file: the defaults
            if (error !== FileViewError.FileNotFound)
                return;
            root.written = "";
            root.broken = false;
            root.saved = {};
        }
        onSaved: root.unsaved = false
        onSaveFailed: error => {
            root.unsaved = true;
            console.warn("settings.json cannot be saved:", FileViewError.toString(error));
        }
    }
}
