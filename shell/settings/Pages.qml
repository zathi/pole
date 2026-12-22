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
            names: { over: "over windows", push: "push windows down" }, when: () => Config.base.topStrip === "auto" },
        bottomPills: { title: "bottom pills", text: "keep a strip for them, hide them when a window reaches them, or turn them off",
            names: { reserve: "reserve space", auto: "auto-hide" } },
        showIdentity: { title: "show user and host", text: "beside the background apps, when nothing else needs saying" },
        closeAfter: { title: "close after", text: "how long a notification stays", names: { 3: "3 s", 5: "5 s", 8: "8 s" } },
        breakReminder: { title: "break reminder", text: "a quiet nudge after this long at the computer",
            names: { 0: "off", 1: "1 h", 2: "2 h" } },
        games: { title: "more games", text: "app ids, separated by commas; steam and gamescope are known already" },

        calendars: { title: "calendar folders", text: "ics files on this computer, separated by commas", files: true },
        addresses: { title: "your addresses", text: "an event someone else organised is an invite" },

        standby: { title: "standby", text: "a black screen with a dim clock; any key or movement wakes it" },
        standbyAfter: { title: "standby after", text: "without touching anything", names: { 2: "2 min", 5: "5 min", 10: "10 min" },
            why: () => Config.base.standby ? "" : "standby is off" },
        lockByItself: { title: "lock by itself",
            text: "first lock the screen yourself and open it with your password; with this on, only the password opens it" },
        lockAfter: { title: "lock after", text: "without touching anything",
            names: { 0: "never", 5: "5 min", 10: "10 min", 15: "15 min", 30: "30 min" }, why: () => alone },
        lockOnSuspend: { title: "lock on suspend", text: "before the computer sleeps", why: () => alone },
        lockMedia: { title: "music on the lock", text: "what plays, with its buttons" },
        lockCount: { title: "notification count on the lock", text: "how many wait, never what they say" },

        privacyMode: { title: "hide what is yours", text: "sharing also counts a recording of the screen",
            names: { off: "never", sharing: "while sharing", on: "always" } }
    })
    readonly property string alone: Config.base.lockByItself ? "" : "lock by itself is off"

    property string open // the page on show, for the rows and the hero that several share

    // groups: [title, settings]. hero is a file in this folder.
    // rows, too: what is drawn its own way. own: what those rows keep in Config.
    // finds: what else on it the search knows. text is for the search too.
    readonly property var all: [
        ...Profiles.all.map(p => ({ name: p.name, section: "profiles", icon: p.icon, hero: "ProfileHero.qml",
            text: `${p.text}. it keeps only what it changes; the rest is as on the other pages`, groups: [], rows: "ProfileRows.qml", finds: [`when ${p.name} comes on by itself`] })),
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
            groups: [["", ["reduceMotion", "followPowerSaver"]]] },
        { name: "network", section: "connections", icon: "wifi", hero: "NetworkHero.qml",
            text: "the connection in use, and the networks around", groups: [], rows: "NetworkRows.qml",
            finds: ["wi-fi", "networks around"] },
        { name: "bluetooth", section: "connections", icon: "bluetooth", hero: "BluetoothHero.qml",
            text: "this computer is seen, and looks for devices, only while this page is open", groups: [], rows: "BluetoothRows.qml",
            finds: ["bluetooth devices"] },
        { name: "displays", section: "system", icon: "display", hero: "DisplaysHero.qml",
            text: "pick here and copy the lines at the end of the page; pole does not change niri's config", groups: [], rows: "DisplayRows.qml",
            finds: ["resolution", "refresh rate", "variable refresh rate", "scale", "rotation"] },
        { name: "keyboard & mouse", section: "system", icon: "settings", hero: "InputHero.qml",
            text: "pick here and copy the lines at the end of the page; pole does not change niri's config", groups: [], rows: "InputRows.qml",
            finds: ["layouts", "switch layout with", "caps lock as", "num lock at start", "repeat after", "repeat rate", "mouse speed", "mouse acceleration", "natural scroll", "left-handed", "tap to click", "off while typing"] },
        { name: "notifications", section: "system", icon: "notifications", hero: "NotificationsHero.qml",
            text: "what may show on the island, and for how long",
            groups: [["", ["closeAfter", "lockCount"]]], rows: "AppRows.qml",
            finds: ["quiet and muted apps"], own: ["quietApps", "mutedApps"] },
        { name: "power", section: "system", icon: "power", hero: "PowerHero.qml",
            text: "the profile in force, and what happens when you step away",
            groups: [], rows: "PowerRows.qml", finds: ["power profile"], own: ["standby", "standbyAfter", "lockAfter", "followPowerSaver"] },
        { name: "sound", section: "system", icon: "volume", hero: "SoundHero.qml",
            text: "where sound goes, and where it comes from", groups: [], rows: "SoundRows.qml",
            finds: ["volume", "output device", "microphone", "input device"] },
        { name: "lock & login", section: "system", icon: "lock", hero: "LockHero.qml",
            text: "when the screen locks, and what it shows then",
            groups: [["when", ["lockByItself", "lockAfter", "lockOnSuspend"]], ["on the lock", ["lockMedia", "lockCount"]]] },
        { name: "privacy", section: "system", icon: "permission", hero: "PrivacyHero.qml",
            text: "what others do not get to see",
            groups: [], rows: "PrivacyRows.qml",
            finds: ["notification text", "clipboard previews", "event titles", "network names", "what plays", "recent apps", "windows others do not see"], own: ["privacyMode", "hides"] },
        { name: "apps", section: "system", icon: "apps", hero: "AppsHero.qml",
            text: "what opens what, and what opens by itself", groups: [], rows: "AppsRows.qml",
            finds: ["search the web with", "open at login", "default apps"], own: ["webSearch", "openAtLogin"] },
        { name: "keybinds", section: "system", icon: "terminal", hero: "BindsHero.qml",
            text: "what pole does when asked, and the key that asks; pole does not change niri's config", groups: [], rows: "BindRows.qml",
            finds: Binds.all.map(a => a.title) },
        { name: "about", section: "system", icon: "file", hero: "AboutHero.qml",
            text: "this computer, and what pole is made of", groups: [], rows: "AboutRows.qml",
            finds: ["up for", "system and kernel", "memory", "disk", "nixos generations"] }
    ]

    function find(name: string): var {
        return all.find(p => p.name === name) ?? null;
    }
    function names(page: var): var {
        return [].concat(...page.groups.map(group => group[1]), (page.own ?? []).filter(n => settings[n]));
    }
    function has(text: string, query: string): bool {
        const all = text.toLowerCase();
        return query.toLowerCase().split(/\s+/).every(word => all.includes(word));
    }
    // every word of the query, anywhere in its name, its line or its values
    function matches(name: string, query: string): bool {
        const setting = settings[name];
        const words = [setting.title, setting.text, ...(Config.all[name].of ?? []).map(v => say(name, v))].join(" ");
        return has(words, query);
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
