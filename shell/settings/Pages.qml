pragma Singleton

import Quickshell
import qs.config
import qs.launcher as Launcher

// What is on each page. A setting is here only when something in Pole reads it.
Singleton {
    // what the minimap, the dock and the background apps are called together. It
    // has not picked the name yet: it is only here.
    readonly property string bottom: "shelf"

    // by its name in Config: what it is called, one line about it, and its values
    // in words where they are not plain already. when hides it.
    readonly property var settings: ({
        theme: { title: "Theme", text: `The windows of Pole, the island and the ${bottom} all wear it`,
            names: { "high-contrast": "high contrast", oled: "OLED" } },
        wallpaperFolder: { title: "Wallpaper folder", text: "PNG and JPG images; one you add shows up at once", files: true },

        reduceMotion: { title: "Reduce motion", text: "Lights, beats and morphs become instant" },
        followPowerSaver: { title: "Follow power saver", text: "Instant while the power saver profile is on" },

        island: { title: "Island", text: "The pill at the top, and what comes on it: notifications, volume, music and recordings" },
        shelf: { title: "Shelf", text: "The minimap, the dock and the corner with the clock, at the bottom" },
        islandShape: { title: "Island shape", text: "Auto hangs when a window reaches it and floats on an empty desktop" },
        topStrip: { title: "Top of the screen", text: "Keep a strip for the island, or hide it when a window reaches the top",
            names: { reserve: "reserve space", auto: "auto-hide" } },
        topReturns: { title: "When it comes back", text: "Over the windows, or pushing them down",
            names: { over: "over windows", push: "push windows down" }, when: () => Draft.base.topStrip === "auto" },
        bottomPills: { title: `Room for the ${bottom}`, text: "Keep a strip for it, hide it when a window reaches it, or turn it off",
            names: { reserve: "reserve space", auto: "auto-hide" } },
        showIdentity: { title: "Show user and host", text: "Beside the background apps, when nothing else needs saying" },
        closeAfter: { title: "Close after", text: "How long a notification stays", names: { 3: "3 s", 5: "5 s", 8: "8 s" } },
        breakReminder: { title: "Break reminder", text: "A quiet nudge after this long at the computer",
            names: { 0: "off", 1: "1 h", 2: "2 h" } },
        levelFor: { title: "Volume and brightness", text: "How long they stay", names: { 1: "1 s", 1.5: "1.5 s", 3: "3 s" } },
        openAfter: { title: "Open it with the pointer", text: "After the pointer rests on it this long, or only with a click",
            names: { 0: "click only", 0.3: "0.3 s", 1: "1 s", 2: "2 s" } },
        islandPage: { title: "Opens on", text: "The tab you see first",
            names: { space: "your space", music: "now playing", last: "the last one" } },
        islandClean: { title: "Keep it clean", text: "Notifications and the rest come in a pill beside it, where the music is" },

        pillsLinger: { title: "Hide again after", text: "Once the pointer leaves", names: { 0.5: "0.5 s", 1: "1 s", 3: "3 s" },
            when: () => Draft.base.bottomPills === "auto" },
        minimap: { title: "Minimap", text: "The workspaces of the screen and their windows, on the left" },
        dockIcons: { title: "Icon size", text: "The dock keeps its height" },
        dockGrows: { title: "Grow under the pointer", text: "And the ones beside it a little" },
        dockShows: { title: "Apps in the dock", text: "Every open app, the ones open on that screen, or only the pinned",
            names: { all: "all open", screen: "this screen", pinned: "pinned" } },
        windowPreviews: { title: "Window previews", text: "Live, over an app with more than one window" },
        previewAfter: { title: "Show them after", text: "With the pointer on the app", names: { 0.5: "0.5 s", 1: "1 s", 2: "2 s" },
            why: () => Draft.base.windowPreviews ? "" : "Window previews are off" },

        appsOrder: { title: "Order", text: "Between apps that fit what you typed as well", names: { used: "most used", name: "by name" } },
        clipboardEnter: { title: "Enter", text: "On something in the clipboard history", names: { paste: "pastes it", copy: "only copies it" } },
        copiesKept: { title: "Keep", text: "How many copies, besides the pinned" },
        copiesFor: { title: "Forget them", text: "The pinned stay", names: { 0: "at log out", 1: "after 1 h", 24: "after 1 day" } },

        shotFolder: { title: "Folder", text: "Where screenshots go", files: true, none: Launcher.Options.usualPictures },
        shotFormat: { title: "Format", text: "JPG is smaller, and loses a little", names: { png: "PNG", jpg: "JPG" } },
        shotCopies: { title: "Copy it too", text: "A saved screenshot is also on the clipboard. niri always copies the one of a window" },
        shotPointer: { title: "Show the pointer", text: "In the picture" },
        recordFolder: { title: "Folder", text: "Where recordings go", files: true, none: Launcher.Options.usualVideos },
        recordFps: { title: "Frames a second", text: "At most" },
        recordQuality: { title: "Quality", text: "A better one makes a larger file", names: { very_high: "very high" } },
        recordSound: { title: "Sound of the computer", text: "How the recorder starts; you can change it there each time" },
        recordMic: { title: "Microphone", text: "How the recorder starts; you can change it there each time" },
        recordPointer: { title: "Show the pointer", text: "In the recording" },

        clock: { title: "Clock", text: "Everywhere in Pole", names: { 24: "24 h", 12: "12 h" } },
        weekStart: { title: "First day of the week", text: "In the calendar" },
        weekNumbers: { title: "Week numbers", text: "Beside each week of the calendar" },

        volumeStep: { title: "Volume step", text: "For one press of a volume key", names: { 1: "1%", 2: "2%", 5: "5%", 10: "10%" } },
        volumeLimit: { title: "Highest volume", text: "Pole does not go over it; another app still can", names: { 60: "60%", 80: "80%", 100: "100%" } },

        games: { title: "More games", text: "App ids, separated by commas; Steam and gamescope are known already" },

        calendars: { title: "Calendar folders", text: "ICS files on this computer, separated by commas", files: true },
        addresses: { title: "Your addresses", text: "An event someone else organised is an invite" },

        standby: { title: "Standby", text: "A black screen with a dim clock; any key or movement wakes it" },
        standbyAfter: { title: "Standby after", text: "Without touching anything", names: { 2: "2 min", 5: "5 min", 10: "10 min" },
            why: () => Draft.base.standby ? "" : "Standby is off" },
        lockByItself: { title: "Lock by itself",
            text: "First lock the screen yourself and open it with your password; with this on, only the password opens it" },
        lockAfter: { title: "Lock after", text: "Without touching anything",
            names: { 0: "never", 5: "5 min", 10: "10 min", 15: "15 min", 30: "30 min" }, why: () => alone },
        lockOnSuspend: { title: "Lock on suspend", text: "Before the computer sleeps", why: () => alone },
        lockFollowsTheme: { title: "Follow the theme", text: "The island, the pills and the password on the lock; off, they are dark" },
        lockMedia: { title: "Music on the lock", text: "What plays, with its buttons" },
        lockCount: { title: "Notification count on the lock", text: "How many wait, never what they say" },

        privacyMode: { title: "Hide what is yours", text: "Sharing also counts a recording of the screen",
            names: { off: "never", sharing: "while sharing", on: "always" } }
    })
    readonly property string alone: Draft.base.lockByItself ? "" : "Lock by itself is off"

    property string open // the page on show, for the rows and the hero that several share

    // groups: [title, settings]. hero is a file in this folder.
    // rows, too: what is drawn its own way. own: what those rows keep in Config.
    // finds: what else on it the search knows. text is for the search too.
    readonly property var all: [
        ...Profiles.all.map(p => ({ name: p.name, section: "profiles", icon: p.icon, hero: "ProfileHero.qml",
            text: `${p.text}. It keeps only what it changes; the rest is as on the other pages`, groups: [], rows: "ProfileRows.qml", finds: [`When ${p.name} comes on by itself`] })),
        { name: "appearance", section: "look & feel", icon: "image", hero: "DeskHero.qml", scene: "look",
            text: "The wallpaper and the colours on every screen",
            groups: [["", ["theme"]], ["Motion", ["reduceMotion"]]] },
        { name: "wallpaper", section: "look & feel", icon: "folder", hero: "DeskHero.qml", scene: "look",
            text: "The image behind the windows, the same on every screen",
            groups: [["", ["wallpaperFolder"]]], rows: "WallpaperRows.qml", finds: ["Images"] },
        { name: "island", section: "look & feel", icon: "window", hero: "DeskHero.qml", scene: "island",
            text: "How the island sits on each screen, and what comes on it",
            groups: [
                ["", ["island"]],
                ["Layout", ["islandShape", "topStrip", "topReturns", "islandClean"]],
                ["Opening it", ["openAfter", "islandPage"]],
                ["Moments", ["closeAfter", "levelFor", "breakReminder", "games"]]
            ], more: "IslandRows.qml", own: ["momentOrder", "momentsOff", "islandOff"],
            finds: ["What comes first", "Screens with the island"] },
        { name: bottom, section: "look & feel", icon: "apps", hero: "DeskHero.qml", scene: "pills",
            text: "The minimap, the dock and the background apps, at the bottom of each screen",
            groups: [["", ["shelf", "bottomPills", "pillsLinger", "minimap", "showIdentity"]],
                ["Dock", ["dockShows", "dockIcons", "dockGrows", "windowPreviews", "previewAfter"]]],
            more: "BottomRows.qml", own: ["cornerOff", "pillsOff"], finds: ["Right corner", `Screens with the ${bottom}`] },
        { name: "launcher & clipboard", section: "look & feel", icon: "search", hero: "LauncherHero.qml",
            text: "What the search finds, and what the clipboard keeps",
            groups: [["Launcher", ["appsOrder"]], ["Clipboard", ["clipboardEnter", "copiesKept", "copiesFor"]]],
            more: "LauncherRows.qml", own: ["searchOff", "hiddenApps"],
            finds: ["What the search looks in", "Hide an app", "Forget what you opened", "Clear what you copied"] },
        { name: "motion", section: "look & feel", icon: "play", hero: "MotionHero.qml",
            text: "How things move; the timings are livery's",
            groups: [["", ["reduceMotion", "followPowerSaver"]]] },
        { name: "network", section: "connections", icon: "wifi", hero: "NetworkHero.qml",
            text: "The connection in use, and the networks around", groups: [], rows: "NetworkRows.qml",
            finds: ["Wi-Fi", "Networks around"] },
        { name: "bluetooth", section: "connections", icon: "bluetooth", hero: "BluetoothHero.qml",
            text: "This computer is seen, and looks for devices, only while this page is open", groups: [], rows: "BluetoothRows.qml",
            finds: ["Bluetooth devices"] },
        { name: "displays", section: "system", icon: "display", hero: "DisplaysHero.qml",
            text: "Pick here and copy the lines at the end of the page; Pole does not change niri's config", groups: [], rows: "DisplayRows.qml",
            finds: ["Resolution", "Refresh rate", "Variable refresh rate", "Scale", "Rotation"] },
        { name: "windows", section: "system", icon: "window", hero: "WindowsHero.qml",
            text: "Pick here and copy the lines at the end of the page; Pole does not change niri's config", groups: [], rows: "WindowRows.qml",
            finds: ["Space between windows", "Rounded corners", "Focus ring", "Focus follows the mouse"] },
        { name: "keyboard & mouse", section: "system", icon: "settings", hero: "InputHero.qml",
            text: "Pick here and copy the lines at the end of the page; Pole does not change niri's config", groups: [], rows: "InputRows.qml",
            finds: ["Layouts", "Switch layout with", "Caps Lock as", "Num Lock at start", "Repeat after", "Repeat rate", "Mouse speed", "Mouse acceleration", "Natural scroll", "Left-handed", "Tap to click", "Off while typing"] },
        { name: "notifications", section: "system", icon: "notifications", hero: "DeskHero.qml", scene: "note",
            text: "What may show on the island, and for how long",
            groups: [["", ["closeAfter", "lockCount"]]], rows: "AppRows.qml",
            finds: ["Quiet and muted apps"], own: ["quietApps", "mutedApps"] },
        { name: "clock & calendar", section: "system", icon: "calendar", hero: "ClockHero.qml",
            text: "How the time and the weeks are written, and your calendars",
            groups: [["", ["clock", "weekStart", "weekNumbers"]], ["Calendars", ["calendars", "addresses"]]] },
        { name: "capture", section: "system", icon: "screenshot", hero: "CaptureHero.qml",
            text: "Screenshots and recordings",
            groups: [["Screenshots", ["shotFolder", "shotFormat", "shotCopies", "shotPointer"]],
                ["Recordings", ["recordFolder", "recordFps", "recordQuality", "recordSound", "recordMic", "recordPointer"]]] },
        { name: "power", section: "system", icon: "power", hero: "PowerHero.qml",
            text: "The profile in force, and what happens when you step away",
            groups: [], rows: "PowerRows.qml", finds: ["Power profile"], own: ["standby", "standbyAfter", "lockAfter", "followPowerSaver"] },
        { name: "sound", section: "system", icon: "volume", hero: "SoundHero.qml",
            text: "Where sound goes, and where it comes from", groups: [], rows: "SoundRows.qml",
            finds: ["Volume", "Output device", "Microphone", "Input device", "Try the speakers", "Players"], own: ["volumeStep", "volumeLimit", "ignoredPlayers"] },
        { name: "lock & login", section: "system", icon: "lock", hero: "LockHero.qml",
            text: "When the screen locks, and what it shows then",
            groups: [["When", ["lockByItself", "lockAfter", "lockOnSuspend"]], ["On the lock", ["lockFollowsTheme", "lockMedia", "lockCount"]]] },
        { name: "privacy", section: "system", icon: "permission", hero: "PrivacyHero.qml",
            text: "What others do not get to see",
            groups: [], rows: "PrivacyRows.qml",
            finds: ["Notification text", "Clipboard previews", "Event titles", "Network names", "What plays", "Recent apps", "Windows others do not see"], own: ["privacyMode", "hides"] },
        { name: "apps", section: "system", icon: "apps", hero: "AppsHero.qml",
            text: "What opens what, and what opens by itself", groups: [], rows: "AppsRows.qml",
            finds: ["Search the web with", "Open at login", "Default apps"], own: ["webSearch", "openAtLogin"] },
        { name: "keybinds", section: "system", icon: "terminal", hero: "BindsHero.qml",
            text: "What Pole does when asked, and the key that asks; Pole does not change niri's config", groups: [], rows: "BindRows.qml",
            finds: Binds.all.map(a => a.title) },
        { name: "about", section: "system", icon: "file", hero: "AboutHero.qml",
            text: "This computer, and what Pole is made of", groups: [], rows: "AboutRows.qml",
            finds: ["Copy settings", "Paste settings", "Up for", "System and kernel", "Memory", "Disk", "NixOS generations"] }
    ]

    // the banner on show: the page's own, or the one that shows what you changed last on it
    readonly property string scene: ({
        theme: "look", wallpaper: "look", wallpaperFolder: "look",
        island: "island", shelf: "pills", islandShape: "island", islandClean: "island", topStrip: "island", topReturns: "island", breakReminder: "island",
        closeAfter: "note", quietApps: "note", mutedApps: "note", bottomPills: "pills", showIdentity: "pills"
    })[Draft.touched] ?? find(open)?.scene ?? ""
    readonly property string hero: ({
        reduceMotion: "MotionHero.qml", followPowerSaver: "MotionHero.qml",
        standby: "PowerHero.qml", standbyAfter: "PowerHero.qml",
        lockMedia: "LockHero.qml", lockCount: "LockHero.qml", privacyMode: "PrivacyHero.qml"
    })[Draft.touched] ?? (Draft.touched !== "" && scene !== "" ? "DeskHero.qml" : (find(open) ?? all[0]).hero)

    function find(name: string): var {
        return all.find(p => p.name === name) ?? null;
    }
    function nameOf(app: string): string {
        return DesktopEntries.byId(app)?.name ?? app;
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

    // a name or a value where it stands on its own. The names below double as what `pole call` takes,
    // and values are written for the middle of a sentence
    function capital(text: string): string {
        return /^(niri|livery)\b/.test(text) ? text : text.charAt(0).toUpperCase() + text.slice(1);
    }
    function shown(name: string, value: var): string {
        return settings[name].files ? say(name, value) : capital(say(name, value));
    }

    // a value in words
    function say(name: string, value: var): string {
        if (typeof value === "boolean")
            return value ? "on" : "off";
        const home = Quickshell.env("HOME") + "/";
        const tilde = v => settings[name].files && v.startsWith(home) ? "~/" + v.slice(home.length) : v;
        if (Array.isArray(value))
            return value.map(tilde).join(", ");
        if (value === "" && settings[name].none)
            return tilde(settings[name].none);
        return settings[name].names?.[value] ?? tilde(String(value));
    }
    // and back, from what was typed
    function parse(name: string, text: string): var {
        const full = v => settings[name].files ? v.replace(/^~(?=\/|$)/, Quickshell.env("HOME")).replace(/(.)\/+$/, "$1") : v;
        if (Array.isArray(Config.all[name].is))
            return text.split(",").map(v => full(v.trim())).filter(v => v !== "");
        const typed = full(text.trim());
        return typed === settings[name].none ? "" : typed || Config.all[name].is;
    }
}
