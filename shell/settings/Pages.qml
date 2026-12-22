pragma Singleton

import Quickshell
import qs.config

// What is on each page. A setting is here only when something in Pole reads it.
Singleton {
    // by its name in Config: what it is called, one line about it, and its values
    // in words where they are not plain already. when hides it.
    readonly property var settings: ({
        theme: { title: "theme", text: "the island, the pills and the lock stay black in every one",
            names: { "high-contrast": "high contrast" } },
        wallpaperFolder: { title: "wallpaper folder", text: "png and jpg images; one you add shows up at once", files: true },

        reduceMotion: { title: "reduce motion", text: "lights, beats and morphs become instant" },
        followPowerSaver: { title: "follow power saver", text: "instant while the power saver profile is on" },

        islandShape: { title: "island shape", text: "auto hangs when a window reaches it and floats on an empty desktop" },
        topStrip: { title: "top of the screen", text: "keep a strip for the island, or hide it when a window reaches the top",
            names: { reserve: "reserve space", auto: "auto-hide" } },
        topReturns: { title: "when it comes back", text: "over the windows, or pushing them down",
            names: { over: "over windows", push: "push windows down" }, when: () => Config.now.topStrip === "auto" },
        bottomPills: { title: "bottom pills", text: "keep a strip for them, hide them when a window reaches them, or turn them off",
            names: { reserve: "reserve space", auto: "auto-hide" } },
        showIdentity: { title: "show user and host", text: "beside the background apps, when nothing else needs saying" },
        closeAfter: { title: "close after", text: "how long a notification stays", names: { 3: "3 s", 5: "5 s", 8: "8 s" } },
        breakReminder: { title: "break reminder", text: "a quiet nudge after this long at the computer",
            names: { 0: "off", 1: "1 h", 2: "2 h" } },
        games: { title: "more games", text: "app ids, separated by commas; steam and gamescope are known already" },

        calendars: { title: "calendar folders", text: "ics files on this computer, separated by commas", files: true },
        addresses: { title: "your addresses", text: "an event someone else organised is an invite" }
    })

    // groups: [title, settings]. hero is a file in this folder.
    readonly property var all: [
        { name: "appearance", section: "look & feel", icon: "image", hero: "AppearanceHero.qml",
            text: "the wallpaper and the colours on every screen",
            groups: [["", ["theme", "wallpaperFolder"]], ["motion", ["reduceMotion"]]] },
        { name: "island & bar", section: "look & feel", icon: "window", hero: "IslandHero.qml",
            text: "how the island and the pills sit on each screen",
            groups: [
                ["layout", ["islandShape", "topStrip", "topReturns", "bottomPills", "showIdentity"]],
                ["moments", ["closeAfter", "breakReminder", "games"]],
                ["calendar", ["calendars", "addresses"]]
            ] },
        { name: "motion", section: "look & feel", icon: "play", hero: "MotionHero.qml",
            text: "how things move; the timings are livery's",
            groups: [["", ["reduceMotion", "followPowerSaver"]]] }
    ]

    function find(name: string): var {
        return all.find(p => p.name === name) ?? null;
    }
    function names(page: var): var {
        return [].concat(...page.groups.map(group => group[1]));
    }
    // every word of the query, anywhere in its name, its line or its values
    function matches(name: string, query: string): bool {
        const setting = settings[name];
        const words = [setting.title, setting.text, ...(Config.all[name].of ?? []).map(v => say(name, v))].join(" ").toLowerCase();
        return query.toLowerCase().split(/\s+/).every(word => words.includes(word));
    }
    function shows(name: string): bool {
        return settings[name].when?.() ?? true;
    }

    // a value in words
    function say(name: string, value: var): string {
        if (typeof value === "boolean")
            return value ? "on" : "off";
        const home = Quickshell.env("HOME") + "/";
        const tilde = v => settings[name].files && v.startsWith(home) ? "~/" + v.slice(home.length) : v;
        if (Array.isArray(value))
            return value.map(tilde).join(", ");
        return settings[name].names?.[value] ?? tilde(String(value));
    }
    // and back, from what was typed
    function parse(name: string, text: string): var {
        const full = v => settings[name].files ? v.replace(/^~(?=\/|$)/, Quickshell.env("HOME")).replace(/(.)\/+$/, "$1") : v;
        if (Array.isArray(Config.all[name].is))
            return text.split(",").map(v => full(v.trim())).filter(v => v !== "");
        return full(text.trim()) || Config.all[name].is;
    }
}
