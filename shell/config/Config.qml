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

        // privacy: when it hides, and what. See Privacy.qml
        privacyMode: { is: "sharing", of: ["off", "sharing", "on"] },
        hides: { is: ["notifications", "clipboard", "calendar", "networks", "music", "recents"] },

        // launcher
        webSearch: { is: "https://duckduckgo.com/?q=" }, // the words go at the end
        openAtLogin: { is: [] }, // desktop ids, in the order they open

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
    // your choices, without what a profile puts over them
    readonly property var base: {
        const values = {};
        for (const name in all)
            values[name] = fits(name, saved[name]) ? saved[name] : all[name].is;
        return values;
    }

    // A profile keeps only what it changes: { night: { when: {…}, rank: 2, set: { theme: "light" } } }.
    // What locks the screen is not a profile's to change, nor what is yours in any of them.
    readonly property list<string> inProfiles: ["theme", "reduceMotion", "followPowerSaver", "islandShape", "topStrip",
        "topReturns", "bottomPills", "showIdentity", "closeAfter", "breakReminder", "standby", "standbyAfter",
        "lockMedia", "lockCount", "privacyMode"]
    readonly property var profiles: isSet(saved.profiles) ? saved.profiles : ({})
    property string profile // the one in force, or "". Written by Settings
    property var byHand: ({}) // chosen on a surface while the profile says something else; until it changes
    onProfileChanged: byHand = {}

    readonly property var now: Object.assign({}, base, profileSet(profile), byHand)

    function isSet(value: var): bool {
        return value !== null && typeof value === "object" && !Array.isArray(value);
    }
    function profileSet(name: string): var {
        const set = profiles[name]?.set;
        const values = {};
        for (const key of inProfiles)
            if (isSet(set) && fits(key, set[key]))
                values[key] = set[key];
        return values;
    }
    // change: { when, rank, set }, any of them. A null inside when or set takes that one out
    function setProfile(name: string, change: var): void {
        const next = Object.assign({}, isSet(profiles[name]) ? profiles[name] : {});
        for (const part in change) {
            if (!isSet(change[part])) {
                next[part] = change[part];
                continue;
            }
            const values = Object.assign({}, isSet(next[part]) ? next[part] : {}, change[part]);
            for (const key in values)
                if (values[key] === null)
                    delete values[key];
            next[part] = values;
        }
        saved = Object.assign({}, saved, { profiles: Object.assign({}, profiles, { [name]: next }) });
        write();
    }

    readonly property string path:
        (Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config") + "/pole/settings.json"
    property bool broken: false // the file is there and makes no sense: it is not written over
    property bool fresh: false // there was no file when Pole started, and nothing has been chosen since
    property bool looked: false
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
        return !same(base[name], all[name].is);
    }

    // from a surface: it shows at once, also over a profile
    function set(name: string, value: var): void {
        if (!fits(name, value)) {
            console.warn(`settings: ${name} cannot be`, JSON.stringify(value));
            return;
        }
        if (name in profileSet(profile))
            byHand = Object.assign({}, byHand, { [name]: value });
        put({ [name]: value });
    }
    // your own choices, several at once: { name: value }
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
    // the file from now on, also with nothing in it: the first run is over
    function keep(): void {
        if (fresh)
            write();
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
        fresh = false;
        written = JSON.stringify(saved, null, 2) + "\n";
        file.setText(written);
    }
    function read(text: string): void {
        looked = true;
        fresh = false;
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
            root.fresh = !root.looked; // later it is an editor saving, or someone clearing it
            root.looked = true;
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
