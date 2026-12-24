pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Everything you can choose about Pole, in ~/.config/pole/settings.json. The file
// holds only what differs from the defaults here, and an edit by hand applies at
// once. A surface reads Config.now.<name>; only Settings writes them, when
// you save.
Singleton {
    id: root

    // is: the default. of: the only values it takes. A name never changes its
    // meaning: files out there have it.
    readonly property var all: ({
        // appearance
        theme: { is: "dark", of: ["dark", "light", "night", "high-contrast", "oled"] },
        themeByDay: { is: false }, // light from dayFrom to dayTo, and theme for the rest
        dayFrom: { is: "07:00", hour: true },
        dayTo: { is: "19:00", hour: true },
        textSize: { is: 100, of: [100, 110, 125] }, // percent
        nightLight: { is: false },
        nightFrom: { is: "20:00", hour: true },
        nightTo: { is: "07:00", hour: true },
        nightWarmth: { is: 4000, of: [5000, 4500, 4000, 3500, 3000] }, // kelvin
        wallpaperFolder: { is: Quickshell.env("HOME") + "/Pictures/wallpapers" },
        wallpaperEvery: { is: 0, of: [0, 10, 30, 60, 1440] }, // minutes; 0 is only by hand
        wallpaperOrder: { is: "name", of: ["name", "random"] },
        wallpaperFit: { is: "fill", of: ["fill", "fit"] },
        wallpaperChange: { is: "instant", of: ["instant", "wipe"] },

        // motion
        reduceMotion: { is: false },
        followPowerSaver: { is: true },

        // the panel that Mod opens
        panelLayout: { is: "mosaic", of: ["mosaic", "wide", "today"] },

        // What Pole starts with is the launcher and the panel. The island
        // and the shelf are off, and each brings everything it does
        island: { is: false }, // also what it says by itself: notifications, volume, recording
        shelf: { is: false }, // the minimap, the dock and the corner
        shelfLit: { is: false }, // the dock and the corner have the light of a tile, and not black
        shelfFloats: { is: false }, // the shelf never hangs from the edge, whatever the island does
        modPanel: { is: true }, // a tap of Mod opens a panel, and with the island off its news comes in the corner
        islandShape: { is: "auto", of: ["auto", "island", "notch"] },
        topStrip: { is: "reserve", of: ["reserve", "auto"] },
        topReturns: { is: "over", of: ["over", "push"] },
        bottomPills: { is: "reserve", of: ["reserve", "auto", "off"] },
        showIdentity: { is: false },
        closeAfter: { is: 5, of: [3, 5, 8] }, // seconds
        breakReminder: { is: 2, of: [0, 1, 2] }, // hours of use; 0 is off
        games: { is: [] }, // app ids
        momentOrder: { is: ["level", "notification", "charging", "finished", "break"] }, // the first wins; see Moments.qml
        momentsOff: { is: [] }, // of those
        openAfter: { is: 1, of: [0, 0.3, 1, 2] }, // seconds the pointer is still; 0 is only by a click
        islandPage: { is: "space", of: ["space", "music", "calendar", "last"] },
        levelFor: { is: 1.5, of: [1, 1.5, 3] }, // seconds
        islandClean: { is: false }, // what it would show goes beside it
        islandOff: { is: [] }, // screens where it does not rest

        // the bottom pills
        dockIcons: { is: "medium", of: ["small", "medium", "large"] },
        dockGrows: { is: true },
        windowPreviews: { is: true },
        previewAfter: { is: 1, of: [0.5, 1, 2] }, // seconds
        dockShows: { is: "all", of: ["all", "screen", "pinned"] },
        minimap: { is: true },
        cornerOff: { is: [] }, // apps, bell, network, volume, clock, date
        pillsLinger: { is: 1, of: [0.5, 1, 3] }, // seconds
        pillsOff: { is: [] }, // screens

        // clock
        clock: { is: "24", of: ["24", "12"] },
        weekStart: { is: "sunday", of: ["sunday", "monday"] },
        weekNumbers: { is: false },

        // calendar
        calendars: { is: [`${Quickshell.env("XDG_DATA_HOME") || Quickshell.env("HOME") + "/.local/share"}/pole/calendars`] },
        addresses: { is: [] }, // yours: an invite comes from someone else

        remindBefore: { is: 0, of: [0, 5, 10, 30] }, // minutes before an event; 0 is never

        // weather: nothing leaves the computer until it is on and has a city
        weather: { is: false },
        weatherCity: { is: [] }, // its name, latitude and longitude
        weatherUnit: { is: "celsius", of: ["celsius", "fahrenheit"] },
        rainWarning: { is: false },

        // notifications, by desktop entry or else by the name the app gives
        quietApps: { is: [] }, // kept in the list, never on the island
        mutedApps: { is: [] }, // not shown and not kept
        quiet: { is: false }, // the Quiet button: only the critical ones show, the others wait in the list

        // privacy: when it hides, and what. See Privacy.qml
        privacyMode: { is: "sharing", of: ["off", "sharing", "on"] },
        hides: { is: ["notifications", "clipboard", "calendar", "networks", "music", "recents"] },

        // launcher
        webSearch: { is: "https://duckduckgo.com/?q=" }, // the words go at the end
        openAtLogin: { is: [] }, // desktop ids, in the order they open
        searchOff: { is: [] }, // files, windows, settings, calculator
        launcherLook: { is: "current", of: ["current", "tiles"] },
        appsOrder: { is: "used", of: ["used", "name"] }, // between two that fit the same
        hiddenApps: { is: [] }, // desktop ids

        // clipboard
        clipboardEnter: { is: "paste", of: ["paste", "copy"] },
        copiesKept: { is: 100, of: [20, 50, 100, 200] }, // besides the pinned
        copiesFor: { is: 0, of: [0, 1, 24, -1] }, // hours; 0 is until you log out, -1 until you clear them

        // capture
        shotFolder: { is: "" }, // "" is Screenshots in your pictures folder
        shotFormat: { is: "png", of: ["png", "jpg"] },
        shotCopies: { is: false }, // also on the clipboard when it is saved
        shotPointer: { is: false },
        recordFolder: { is: "" }, // "" is Recordings in your videos folder
        recordFps: { is: 60, of: [30, 60, 120] },
        recordQuality: { is: "very_high", of: ["medium", "high", "very_high", "ultra"] },
        recordSound: { is: false },
        recordMic: { is: false },
        recordPointer: { is: true },

        // sound
        volumeStep: { is: 5, of: [1, 2, 5, 10] },
        volumeLimit: { is: 100, of: [60, 80, 100] },
        // what Pole itself plays: see services/Chimes.qml
        sounds: { is: true },
        soundStyle: { is: "soft", of: ["soft", "tap", "livery"] }, // the folders in shell/sounds
        soundVolume: { is: 70, of: Array.from({ length: 21 }, (_, i) => i * 5) }, // percent
        ignoredPlayers: { is: [] }, // by the name they give

        // power
        saverBelow: { is: 0, of: [0, 10, 20, 30] }, // percent of the battery; 0 is never

        // standby and lock
        standby: { is: true },
        dimAfter: { is: 0, of: [0, 1, 2, 5] }, // minutes; 0 is never
        suspendAfter: { is: 0, of: [0, 15, 30, 60] }, // minutes; 0 is never
        standbyAfter: { is: 5, of: [2, 5, 10, 15, 30] }, // minutes, never more than lockAfter: see settled()
        lockByItself: { is: false }, // off until you turn it on
        lockAfter: { is: 10, of: [0, 5, 10, 15, 30] }, // minutes; 0 is never
        lockOnSuspend: { is: true },
        lockMedia: { is: true },
        lockCount: { is: true },
        lockText: { is: false }, // what the last one says, beside how many wait
        notesFor: { is: 0, of: [0, 1, 7, 30] }, // days; 0 is until you clear them
        lockFollowsTheme: { is: false }, // the lock is dark until you say so

        // the settings themselves: where the preview of a page goes
        settingsPreview: { is: "top", of: ["top", "side"] },

        // For niri, and which app opens what: kept, and nothing uses them yet. Pole will
        // write them to a file of its own that niri includes. Each has only what differs
        // from what is in force; see NiriFile.qml and Defaults.qml
        niriScreens: { is: {} }, // { connector: { mode, rate, scale, transform, vrr, x, y } }
        niriWindows: { is: {} }, // gaps, corner, ring, width, follows
        niriInput: { is: {} }, // { "mouse/accel-speed": value }
        niriKeys: { is: {} }, // { "launcher toggle": "Mod+Space" }
        niriHidden: { is: [] }, // app ids others do not see in a shared screen
        defaultApps: { is: {} } // { kind: desktop id }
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
    readonly property list<string> inProfiles: ["theme", "nightLight", "reduceMotion", "followPowerSaver", "island", "shelf", "islandShape", "topStrip",
        "topReturns", "bottomPills", "showIdentity", "closeAfter", "breakReminder", "standby", "standbyAfter",
        "lockMedia", "lockCount", "lockText", "lockFollowsTheme", "privacyMode"]
    readonly property var profiles: isSet(saved.profiles) ? saved.profiles : ({})
    property string profile // the one in force, or "". Written by Settings
    property var byHand: ({}) // chosen on a surface while the profile or the hour says something else; until it changes
    onProfileChanged: byHand = {}
    property bool day: false // it is between dayFrom and dayTo. Written by Settings
    readonly property var hours: base.themeByDay && day ? { theme: "light" } : ({})
    onHoursChanged: if (base.themeByDay) byHand = {}

    readonly property var now: settled(Object.assign({}, base, hours, profileSet(profile), byHand))

    // Standby comes before the lock or with it. Without a lock there is no end to it
    function latest(values: var): real {
        return values.lockByItself && values.lockAfter > 0 ? values.lockAfter : Infinity;
    }
    function settled(values: var): var {
        return values.standbyAfter > latest(values) ? Object.assign({}, values, { standbyAfter: latest(values) }) : values;
    }

    function isSet(value: var): bool {
        return value !== null && typeof value === "object" && !Array.isArray(value);
    }
    function profileSet(name: string): var {
        return fitting(profiles[name]?.set);
    }
    // what a profile may change, out of what it says
    function fitting(set: var): var {
        const values = {};
        for (const key of inProfiles)
            if (isSet(set) && fits(key, set[key]))
                values[key] = set[key];
        return values;
    }
    // all of one profile, in the place of what it was
    function keepProfile(name: string, whole: var): void {
        saved = Object.assign({}, saved, { profiles: Object.assign({}, profiles, { [name]: whole }) });
        write();
    }

    readonly property string path:
        (Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config") + "/pole/settings.json"
    property bool broken: false // the file is there and makes no sense: it is not written over
    property bool fresh: false // there was no file when Pole started, and nothing has been chosen since
    property bool looked: false
    property bool unsaved: false // the last change did not reach the disk
    property string written: "" // the file as it was last read or written

    // "9:30" as minutes, or -1, and back
    function minutes(text: var): int {
        const found = String(text ?? "").match(/^(\d{1,2}):(\d{2})$/);
        return found && found[1] < 24 && found[2] < 60 ? found[1] * 60 + Number(found[2]) : -1;
    }
    function hour(minute: int): string {
        return [Math.floor(minute / 60), minute % 60].map(n => String(n).padStart(2, "0")).join(":");
    }
    // also over midnight; from and to the same is never
    function within(minute: real, from: int, to: int): bool {
        return from >= 0 && to >= 0 && from !== to && (from < to ? minute >= from && minute < to : minute >= from || minute < to);
    }

    function same(a: var, b: var): bool {
        return JSON.stringify(a) === JSON.stringify(b);
    }
    // the right kind of value, and one of those it takes
    function fits(name: string, value: var): bool {
        const { is, of, hour } = all[name] ?? {};
        if (is === undefined || value === undefined || value === null)
            return false;
        if (Array.isArray(is))
            return Array.isArray(value) && value.every(v => typeof v === "string");
        if (isSet(is))
            return isSet(value);
        if (hour)
            return minutes(value) >= 0;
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
        // where the hour picks the theme, one by hand is for now and not for every night
        if (name === "theme" && base.themeByDay) {
            byHand = Object.assign({}, byHand, { theme: value });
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

    // several changes at once are one write
    function write(): void {
        if (broken)
            return;
        fresh = false;
        Qt.callLater(flush);
    }
    function flush(): void {
        if (broken)
            return;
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
            if (error !== FileViewError.FileNotFound) {
                root.broken = true; // there, and it cannot be opened
                root.looked = true;
                return;
            }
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
