pragma Singleton

import Quickshell
import qs.config
import qs.kit
import qs.launcher as Launcher
import qs.services
import qs.settings

// What is on each page. A setting is here only when something in Pole reads it.
Singleton {
    // what the minimap, the dock and the background apps are called together
    readonly property string bottom: "shelf"

    // by its name in Config: what it is called, one line about it, and its values
    // in words where they are not plain already. when hides it.
    readonly property var settings: ({
        theme: { title: "Theme", text: `The windows of Pole, the island and the ${bottom} all wear it`,
            names: { "high-contrast": "high contrast", oled: "OLED" } },
        themeByDay: { title: "Light by day", text: "The light theme between two hours, and the one you picked for the rest" },
        dayFrom: { title: "Day starts", text: "Light from here" },
        dayTo: { title: "Day ends", text: "Then the theme you picked" },
        textSize: { title: "Text size", text: "In the launcher, the panels and the settings",
            names: { 100: "100%", 110: "110%", 125: "125%" } },
        nightLight: { title: "Night light", text: "Warmer screens between two hours, easier on the eyes" },
        nightFrom: { title: "Night light starts", text: "Warmer from here" },
        nightTo: { title: "Night light ends", text: "Then as before" },
        nightWarmth: { title: "How warm", text: "Fewer kelvins are warmer",
            names: { 5000: "5000 K", 4500: "4500 K", 4000: "4000 K", 3500: "3500 K", 3000: "3000 K" }, when: () => Draft.base.nightLight },
        wallpaperFolder: { says: true, title: "Wallpaper folder", text: "PNG and JPG images; one you add shows up at once", files: true },
        wallpaperEvery: { title: "Change by itself", text: "To another one in the folder",
            names: { 0: "never", 10: "10 min", 30: "30 min", 60: "1 h", 1440: "1 day" } },
        wallpaperOrder: { under: "wallpaperEvery", title: "Which comes next", text: "By name, or any other",
            names: { name: "by name", random: "any" }, when: () => Draft.base.wallpaperEvery > 0 },
        wallpaperFit: { title: "On the screen", text: "Filled, with its edges cut, or whole",
            names: { fill: "filled", fit: "whole" } },
        wallpaperChange: { title: "The change", text: "At once, or over the one before",
            names: { instant: "at once", wipe: "wipe" } },

        reduceMotion: { title: "Reduce motion", text: "Lights, beats and morphs become instant" },
        followPowerSaver: { says: true, title: "Follow power saver", text: "Instant while the power saver profile is on" },

        // the switch on top of their pages, and what a profile may change
        island: { says: true, title: "Island", text: "The pill at the top, and what comes on it: notifications, volume, music and recordings" },
        shelf: { says: true, title: capital(bottom), text: "The minimap, the dock and the corner with the clock, at the bottom" },
        modPanel: { says: true, title: "Panel", text: "A tap of Mod opens it, and apps no longer notice Mod pressed on its own" },
        islandShape: { says: true, title: "Island shape", text: "Auto hangs when a window reaches it and floats on an empty desktop" },
        topStrip: { says: true, title: "Top of the screen", text: "The island keeps it, or hides when a window reaches it",
            names: { reserve: "keep a strip", auto: "hide" } },
        topReturns: { under: "topStrip", title: "When it comes back", text: "Over the windows, or pushing them down",
            names: { over: "over windows", push: "push them" }, when: () => Draft.base.topStrip === "auto" },
        bottomPills: { title: `For the ${bottom}`, text: "Keep a strip, or hide when a window reaches it",
            names: { reserve: "keep a strip", auto: "hide" }, of: ["reserve", "auto"] }, // off is the switch's
        showIdentity: { title: "Show user and host", text: "Beside the background apps, when nothing else needs saying" },
        closeAfter: { title: "A notification stays", text: "On the island or in the corner", names: { 3: "3 s", 5: "5 s", 8: "8 s" },
            why: () => silent },
        breakReminder: { title: "Break reminder", text: "A quiet nudge after this long at the computer",
            names: { 0: "off", 1: "1 h", 2: "2 h" } },
        levelFor: { title: "Volume and brightness", text: "How long they stay", names: { 1: "1 s", 1.5: "1.5 s", 3: "3 s" } },
        openAfter: { title: "When the pointer rests", text: "On the island, before it opens",
            names: { 0: "click only", 0.3: "0.3 s", 1: "1 s", 2: "2 s" } },
        islandPage: { title: "Opens on", text: "The tab you see first",
            names: { space: "your space", music: "now playing", last: "last" } },
        islandClean: { says: true, title: "Keep it clean", text: "News comes in a pill beside it" },

        pillsLinger: { under: "bottomPills", title: "Hide again after", text: "Once the pointer leaves", names: { 0.5: "0.5 s", 1: "1 s", 3: "3 s" },
            when: () => Draft.base.bottomPills === "auto" },
        shelfFloats: { says: true, title: "Dock and corner always float", text: "With the minimap, also where a window reaches the edge" },
        shelfLit: { says: true, title: "Light on the dock and corner", text: "While they float; the minimap stays as it is" },
        minimap: { title: "Minimap", text: "The workspaces of the screen and their windows, on the left" },
        dockIcons: { title: "Icon size", text: "The dock keeps its height" },
        dockGrows: { title: "Grow under the pointer", text: "And the ones beside it a little" },
        dockShows: { title: "Apps in the dock", text: "Every open app, the ones open on that screen, or only the pinned",
            names: { all: "all open", screen: "this screen", pinned: "pinned" } },
        windowPreviews: { says: true, title: "Window previews", text: "Live, over an app with more than one window" },
        previewAfter: { under: "windowPreviews", title: "Show them after", text: "With the pointer on the app", names: { 0.5: "0.5 s", 1: "1 s", 2: "2 s" },
            why: () => Draft.base.windowPreviews ? "" : "Window previews are off" },

        appsOrder: { title: "Order", text: "Between apps that fit what you typed as well", names: { used: "most used", name: "by name" } },
        clipboardEnter: { title: "Enter on a copy", text: "In the clipboard history", names: { paste: "pastes it", copy: "only copies it" } },
        copiesKept: { says: true, title: "Keep", text: "How many copies, besides the pinned; past that, the oldest goes" },
        copiesFor: { title: "Forget them", text: "The pinned stay", names: { 0: "at log out", 1: "after 1 h", 24: "after 1 day", "-1": "never" },
            note: () => Draft.base.copiesFor < 0 ? `They stay on this computer's disk until you clear them, up to the ${Draft.base.copiesKept} you keep` : "" },

        shotFolder: { title: "Folder", text: "Where screenshots go", files: true, none: Launcher.Options.usualPictures },
        shotFormat: { title: "Format", text: "JPG is smaller, and loses a little", names: { png: "PNG", jpg: "JPG" } },
        shotCopies: { says: true, title: "Copy it too", text: "A saved screenshot is also on the clipboard. niri always copies the one of a window" },
        shotPointer: { title: "Show the pointer", text: "In the picture" },
        recordFolder: { title: "Folder", text: "Where recordings go", files: true, none: Launcher.Options.usualVideos },
        recordFps: { title: "Frames a second, at most", text: "Of a recording" },
        recordQuality: { title: "Quality", text: "A better one makes a larger file", names: { very_high: "very high" } },
        recordSound: { says: true, title: "Sound of the computer", text: "How the recorder starts; you can change it there each time" },
        recordMic: { says: true, title: "Microphone", text: "How the recorder starts; you can change it there each time" },
        recordPointer: { title: "Show the pointer", text: "In the recording" },

        clock: { title: "Clock", text: "Everywhere in Pole", names: { 24: "24 h", 12: "12 h" } },
        weekStart: { title: "First day of the week", text: "In the calendar" },
        weekNumbers: { title: "Week numbers", text: "Beside each week of the calendar" },

        sounds: { says: true, title: "Pole sounds", text: "Short tones when something changes" },
        soundStyle: { title: "Style", text: "", names: { soft: "Soft", tap: "Tap", livery: "livery" }, why: () => mute },
        soundVolume: { title: "Volume of the sounds", text: "", why: () => mute },
        volumeStep: { title: "One press", text: "Of a volume key", names: { 1: "1%", 2: "2%", 5: "5%", 10: "10%" } },
        volumeLimit: { says: true, title: "Highest volume", text: "Another app can still go over it", names: { 60: "60%", 80: "80%", 100: "100%" } },

        games: { says: true, title: "More games", text: "App ids, separated by commas; Steam and gamescope are known already" },

        calendars: { says: true, title: "Calendar folders", text: "ICS files on this computer, separated by commas", files: true },
        addresses: { says: true, title: "Your addresses", text: "An event someone else organised is an invite" },

        saverBelow: { says: true, title: "With little battery", text: "Power saver under this, and back once it charges",
            names: { 0: "never", 10: "10%", 20: "20%", 30: "30%" }, when: () => Power.available },

        remindBefore: { title: "Remind me before", text: "Once for each event",
            names: { 0: "never", 5: "5 min", 10: "10 min", 30: "30 min" },
            why: () => silent },
        weather: { says: true, title: "Weather", text: "Of the city you pick, from Open-Meteo" },
        weatherUnit: { under: "weather", title: "Temperature", text: "How it is written", names: { celsius: "°C", fahrenheit: "°F" } },
        rainWarning: { under: "weather", title: "Rain warning", text: "When it is likely within the hour",
            why: () => !Draft.base.weather ? "The weather is off" : silent },
        standby: { says: true, title: "Standby", text: "A black screen with a dim clock; any key or movement wakes it" },
        dimAfter: { title: "Dim the screen", text: "Darker, until you touch something",
            names: { 0: "never", 1: "1 min", 2: "2 min", 5: "5 min" } },
        suspendAfter: { says: true, title: "Suspend", text: "Not during a video, a game, a call, music or a recording",
            names: { 0: "never", 15: "15 min", 30: "30 min", 60: "1 h" } },
        standbyAfter: { under: "standby", title: "Standby after", text: "Without touching anything", names: { 2: "2 min", 5: "5 min", 10: "10 min", 15: "15 min", 30: "30 min" },
            able: minutes => minutes <= Config.latest(Draft.base),
            why: () => Draft.base.standby ? "" : "Standby is off" },
        lockByItself: { says: true, title: "Lock by itself",
            text: "First lock the screen yourself and open it with your password; with this on, only the password opens it" },
        lockAfter: { under: "lockByItself", title: "Lock after", text: "Without touching anything",
            names: { 0: "never", 5: "5 min", 10: "10 min", 15: "15 min", 30: "30 min" }, why: () => alone },
        lockOnSuspend: { under: "lockByItself", title: "Lock on suspend", text: "Before the computer sleeps", why: () => alone },
        lockFollowsTheme: { says: true, title: "Lock screen", text: "Wears the theme too; off, it is dark" },
        lockMedia: { title: "Music on the lock", text: "What plays, with its buttons" },
        lockCount: { title: "Notification count on the lock", text: "How many wait" },
        lockText: { says: true, under: "lockCount", title: "What the last one says", text: "Beside the count, for anyone to read; privacy can still hide it",
            why: () => Draft.base.lockCount ? "" : "The count is off" },
        notesFor: { says: true, title: "Keep them for", text: "In the list, which starts empty each time Pole does",
            names: { 0: "until cleared", 1: "1 day", 7: "7 days", 30: "30 days" } },

        launcherLook: { title: "Look", text: "Of the launcher and the clipboard", names: { current: "one piece", tiles: "tiles" } },
        panelLayout: { title: "Layout", text: "Of the panel that Mod opens", names: { mosaic: "mosaic", wide: "wide cover", today: "today" } },
        privacyMode: { says: true, title: "Hide what is yours", text: "Sharing also counts a recording of the screen",
            names: { off: "never", sharing: "while sharing", on: "always" } }
    })
    // what comes by itself comes on the island, or with the panel on in the corner
    readonly property string silent: Draft.base.island || Draft.base.modPanel ? "" : "The island and the panel are off"
    readonly property string mute: Draft.base.sounds ? "" : "Pole sounds are off"
    readonly property string alone: Draft.base.lockByItself ? "" : "Lock by itself is off"

    property string open // the page on show, for the rows and the hero that several share
    property string found // what a search led to: a setting's name, or a title
    property string screen // picked on the banner of the displays
    property string wall // the screen whose wallpaper is on show, or "" for all
    readonly property var picked: NiriFile.screens.find(s => s.name === screen) ?? NiriFile.screens[0] ?? null

    // One entry each, also for the tabs of a page: the menu below puts them together.
    // groups: [title, settings, the column]. hero is a file in this folder. rows, too:
    // the cards drawn their own way, after them. own: what those keep in Config.
    // finds: the titles there that the search knows. text is for the search too.
    readonly property var all: [
        ...Profiles.all.map(p => ({ name: p.name, profile: true, icon: p.icon, hero: "ProfileHero.qml",
            text: `${p.text}. It keeps only what it changes; the rest is as on the other pages`, groups: [], rows: "ProfileRows.qml", finds: [`When ${p.name} comes on by itself`] })),
        { name: "appearance", tab: "Theme", icon: "appearance", hero: "DeskHero.qml", scene: "look",
            text: "The colours of the whole shell",
            groups: [["", ["textSize", "lockFollowsTheme"], "left"]], rows: "ThemeRows.qml", own: ["theme", "themeByDay", "dayFrom", "dayTo"], finds: ["The hours of the day"] },
        { name: "wallpaper", tab: "Wallpaper", icon: "wallpaper", hero: "DeskHero.qml", scene: "wall",
            text: "The image behind the windows",
            groups: [["", ["wallpaperEvery", "wallpaperOrder"], "left"], ["", ["wallpaperFit", "wallpaperChange"], "right"], ["", ["wallpaperFolder"], "left"]], rows: "WallpaperRows.qml", finds: ["Images", "Where", "Lock screen"] },
        { name: "motion", tab: "Motion", icon: "play", hero: "MotionHero.qml",
            text: "How things move; the timings are livery's",
            groups: [["", ["reduceMotion"], "left"], ["", ["followPowerSaver"], "right"]] },
        { name: "panel", icon: "panel", hero: "PanelHero.qml", tall: true,
            power: "modPanel",
            text: "How the panel that Mod opens is laid out",
            groups: [], rows: "PanelRows.qml", own: ["panelLayout"], finds: ["Open and close", "Search"] },
        { name: "island", icon: "island", hero: "DeskHero.qml", scene: "island",
            power: "island",
            text: "How the island sits on each screen, and what comes on it",
            groups: [
                ["Opening it", ["openAfter", "islandPage"], "left"],
                ["Room", ["topStrip", "topReturns", "islandClean"], "left"],
                ["How long", ["closeAfter", "levelFor", "breakReminder"], "left"],
                ["Games", ["games"], "left"]
            ], rows: "IslandRows.qml", own: ["islandShape", "momentOrder", "momentsOff", "islandOff"],
            finds: ["What comes first", "Screens"] },
        { name: bottom, icon: "shelf", hero: "DeskHero.qml", scene: "pills",
            power: "shelf",
            text: "The minimap, the dock and the background apps, at the bottom of each screen",
            groups: [["Room", ["bottomPills", "pillsLinger", "showIdentity"], "left"], ["", ["minimap", "shelfFloats", "shelfLit"], "right"],
                ["Dock", ["dockShows", "dockIcons", "dockGrows", "windowPreviews", "previewAfter"], "left"]],
            rows: "BottomRows.qml", own: ["cornerOff", "pillsOff"], finds: ["Right corner", "Background apps", "Network", "Volume", "Time", "Date", "Screens"] },
        { name: "launcher & clipboard", icon: "search", hero: "LauncherLookHero.qml", tall: true,
            text: "What the search finds, and what the clipboard keeps",
            groups: [["Launcher", ["appsOrder"], "left"], ["Clipboard", ["clipboardEnter", "copiesKept", "copiesFor"], "right"]],
            rows: "LauncherRows.qml", own: ["launcherLook", "searchOff", "hiddenApps"],
            finds: ["What the search looks in", "Hide an app", "What you opened", "What you copied"] },
        { name: "notifications", icon: "notifications", hero: "DeskHero.qml", scene: "note",
            text: "What may show on the island, and for how long. Quiet and muted apps",
            groups: [["", ["closeAfter", "notesFor"], "left"], ["On the lock", ["lockCount", "lockText"], "left"]], rows: "AppRows.qml",
            finds: ["Apps"], own: ["quietApps", "mutedApps"] },
        { name: "clock & calendar", tab: "Clock and calendar", icon: "calendar", hero: "ClockHero.qml",
            text: "How the time and the weeks are written, and your calendars",
            groups: [["Clock", ["clock", "weekStart", "weekNumbers"], "left"], ["Calendars", ["calendars", "addresses", "remindBefore"], "right"]] },
        { name: "weather", tab: "Weather", icon: "brightness", hero: "WeatherHero.qml",
            text: "The temperature and the rain of a city",
            groups: [["", ["weather", "weatherUnit", "rainWarning"], "left"]], rows: "WeatherRows.qml", own: ["weatherCity"], finds: ["City", "Find a city", "Open-Meteo"] },
        { name: "network", icon: "wifi", hero: "NetworkHero.qml", part: Spec.widePart,
            text: "The connection in use, and the networks around", groups: [], rows: "NetworkRows.qml",
            finds: ["Wi-Fi", "Networks around"] },
        { name: "bluetooth", icon: "bluetooth", hero: "BluetoothHero.qml",
            text: "This computer is seen, and looks for devices, only while this page is open", groups: [], rows: "BluetoothRows.qml",
            finds: ["Devices"] },
        { name: "sound", icon: "volume", hero: "SoundHero.qml",
            text: "Where sound goes, and where it comes from. Volume, speakers and microphone",
            groups: [["Volume keys", ["volumeStep", "volumeLimit"], "right"]], rows: "SoundRows.qml",
            finds: ["Plays on", "Listens with", "Level", "Try the speakers", "Players", "Volume of each app", "Sounds"], own: ["ignoredPlayers", "sounds", "soundStyle", "soundVolume"] },
        { name: "displays", tab: "Screens", icon: "display", hero: "DisplaysHero.qml", tall: true,
            text: "The size, the rate and the place of each screen", groups: [], rows: "DisplayRows.qml", own: ["niriScreens", "nightLight", "nightWarmth", "nightFrom", "nightTo"],
            finds: ["The hours of the night", "Resolution", "Refresh rate", "Variable refresh", "Scale", "Rotation"] },
        { name: "windows", tab: "Windows", icon: "windows", hero: "WindowsHero.qml",
            text: "How niri lays windows out", groups: [], rows: "WindowRows.qml", own: ["niriWindows"],
            finds: ["Space between windows", "Rounded corners", "Focus ring", "Ring width", "Focus follows the mouse"] },
        { name: "keyboard & mouse", tab: "Keyboard and mouse", icon: "keyboard", hero: "InputHero.qml",
            text: "Layouts, speed and scroll", groups: [], rows: "InputRows.qml", own: ["niriInput"],
            finds: ["Layouts", "Switch layout with", "Caps Lock as", "Num Lock at start", "Repeat after", "Repeat rate", "Mouse", "Speed", "Acceleration", "Natural scroll", "Left-handed", "Touchpad", "Tap to click", "Off while typing"] },
        { name: "keybinds", tab: "Keybinds", icon: "terminal", hero: "BindsHero.qml",
            text: "What Pole does when asked, and the key that asks", groups: [], rows: "BindRows.qml", own: ["niriKeys"],
            finds: Binds.all.map(a => a.title) },
        { name: "power", icon: "power", hero: "PowerHero.qml",
            text: "The profile in force, and what happens when you step away",
            groups: [], rows: "PowerRows.qml", finds: ["Power profile", "Stop charging early"], own: ["standby", "dimAfter", "suspendAfter", "standbyAfter", "lockAfter", "followPowerSaver", "saverBelow"] },
        { name: "lock & login", tab: "Lock and login", icon: "lock", hero: "LockHero.qml",
            text: "When the screen locks, and what it shows then",
            groups: [["When", ["lockByItself", "lockAfter", "lockOnSuspend"], "left"], ["On the lock", ["lockFollowsTheme", "lockMedia", "lockCount", "lockText"], "right"]] },
        { name: "privacy", tab: "Privacy", icon: "permission", hero: "PrivacyHero.qml",
            text: "What others do not get to see",
            groups: [["", ["privacyMode"], "left"]], rows: "PrivacyRows.qml",
            finds: ["Notification text", "Clipboard previews", "Event titles", "Network names", "What plays", "Recent apps", "Windows others do not see"], own: ["hides", "niriHidden"] },
        { name: "apps", icon: "apps", hero: "AppsHero.qml",
            text: "What opens what, and what opens by itself", groups: [], rows: "AppsRows.qml",
            finds: ["Search the web with", "Open at login", "Default apps"], own: ["webSearch", "openAtLogin", "defaultApps"] },
        { name: "capture", icon: "screenshot", hero: "CaptureHero.qml",
            text: "Screenshots and recordings",
            groups: [["Screenshots", ["shotFolder", "shotFormat", "shotCopies", "shotPointer"], "left"],
                ["Recordings", ["recordFolder", "recordFps", "recordQuality", "recordSound", "recordMic", "recordPointer"], "right"]] },
        { name: "about", icon: "file", hero: "AboutHero.qml",
            text: "This computer, and what Pole is made of", groups: [], rows: "AboutRows.qml",
            finds: ["Copy settings", "Paste settings", "Up for", "System", "Compositor", "NixOS generations", "Where the preview goes", "Hardware", "Processor", "Graphics", "Graphics memory", "Memory", "Disk", "Motherboard", "Screens"] }
    ]

    // The menu: a page is one entry above or a few of them, as tabs. now is a word on
    // what is in force there. About goes alone at the bottom.
    readonly property var menu: [
        { name: "Appearance", section: "Pole", tabs: ["appearance", "wallpaper", "motion"], now: () => shown("theme", Config.now.theme) },
        { name: "Panel", section: "Pole", now: () => !isOn("panel", Config.now) ? "Off" : shown("panelLayout", Config.now.panelLayout) },
        { name: "Island", section: "Pole", now: () => !isOn("island", Config.now) ? "Off" : ({ auto: "Auto", island: "Floats", notch: "Hangs" })[Config.now.islandShape] },
        { name: capital(bottom), section: "Pole", now: () => !isOn(bottom, Config.now) ? "Off" : ({ reserve: "Stays", auto: "Hides", off: "Off" })[Config.now.bottomPills] },
        { name: "Launcher & clipboard", section: "Pole" },
        { name: "Notifications", section: "Pole", now: () => shown("closeAfter", Config.now.closeAfter) },
        { name: "Clock & calendar", section: "Pole", tabs: ["clock & calendar", "weather"], now: () => shown("clock", Config.now.clock) },
        { name: "Network", section: "Connections", now: () => !Network.connected ? "Off" : Privacy.hides("networks") ? "On" : Network.name },
        { name: "Bluetooth", section: "Connections", now: () => {
            const on = Bluetooth.on ? Bluetooth.mine.filter(d => d.connected).length : 0;
            return !Bluetooth.available ? "" : on > 0 ? `${on} on` : Bluetooth.on ? "On" : "Off";
        } },
        { name: "Sound", section: "Connections", now: () => !Audio.available ? "" : Audio.muted ? "Muted" : String(Audio.volume) },
        { name: "Displays & windows", section: "Computer", tabs: ["displays", "windows"],
            now: () => Quickshell.screens.length === 1 ? "1 screen" : `${Quickshell.screens.length} screens` },
        { name: "Keyboard & mouse", section: "Computer", tabs: ["keyboard & mouse", "keybinds"],
            now: () => NiriFile.inputValue("keyboard/xkb/layout", "").split(",").filter(l => l !== "").join(" ").toUpperCase() },
        { name: "Power", section: "Computer", now: () => Power.hasProfiles ? capital(Power.profile) : "" },
        { name: "Lock & privacy", section: "Computer", tabs: ["lock & login", "privacy"] },
        { name: "Apps", section: "Computer" },
        { name: "Capture", section: "Computer", now: () => shown("shotFormat", Config.now.shotFormat) },
        { name: "About", section: "", now: () => Computer.version }
    ].map(m => Object.assign({ tabs: [m.name.toLowerCase()], now: () => "" }, m, { icon: "" }))
        .map(m => Object.assign(m, { icon: find(m.tabs[0]).icon }))

    // Some pages have one switch for all of it
    function switches(name: string): bool {
        return !!find(name)?.power;
    }
    function isOn(name: string, values: var): bool {
        return !switches(name) || values[find(name).power];
    }
    function under(name: string): var {
        return menu.find(m => m.tabs.includes(name)) ?? null;
    }
    // the page and its tab, where a result says where it is
    function where(name: string): string {
        const entry = under(name);
        return !entry ? `Profile ${capital(name)}` : entry.tabs.length > 1 ? `${entry.name} · ${find(name).tab}` : entry.name;
    }

    // the banner on show: the page's own, or the one that shows what you changed last on it
    readonly property string scene: ({
        nightLight: "warm", nightFrom: "warm", nightTo: "warm", nightWarmth: "warm",
        theme: "look", textSize: "look", themeByDay: "look", dayFrom: "look", dayTo: "look", wallpaper: "wall", wallpaperFolder: "wall", wallpaperEvery: "wall", wallpaperOrder: "wall", wallpaperFit: "wall", wallpaperChange: "wall",
        island: "island", shelf: "pills", islandShape: "island", islandClean: "island", topStrip: "island", topReturns: "island", breakReminder: "island",
        closeAfter: "note", quietApps: "note", mutedApps: "note", bottomPills: "pills", showIdentity: "pills"
    })[Draft.touched] ?? find(open)?.scene ?? ""
    readonly property string hero: ({
        launcherLook: "LauncherLookHero.qml",
        appsOrder: "LauncherHero.qml", hiddenApps: "LauncherHero.qml", searchOff: "LauncherHero.qml",
        clipboardEnter: "LauncherHero.qml", copiesKept: "LauncherHero.qml", copiesFor: "LauncherHero.qml",
        reduceMotion: "MotionHero.qml", followPowerSaver: "MotionHero.qml",
        standby: "PowerHero.qml", standbyAfter: "PowerHero.qml", dimAfter: "PowerHero.qml", suspendAfter: "PowerHero.qml",
        lockMedia: "LockHero.qml", lockCount: "LockHero.qml", lockText: "LockHero.qml", privacyMode: "PrivacyHero.qml"
    })[Draft.touched] ?? (Draft.touched !== "" && scene !== "" ? "DeskHero.qml" : (find(open) ?? all[0]).hero)

    // pages that are now a part of another: `pole call` still takes their names
    readonly property var moved: ({ "night light": "displays" })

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
    // what the launcher finds and how, in the foot of its previews
    function finds(view: var): string {
        return [view.appsOrder === "name" ? "By name" : "Most used first", view.searchOff.includes("calculator") ? "" : "= calculates",
            view.hiddenApps.length > 0 ? `${view.hiddenApps.length} hidden` : ""].filter(t => t !== "").join(" · ");
    }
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
        if (Config.all[name].hour)
            return Dates.time(new Date(2000, 0, 1, 0, Config.minutes(value)));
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
