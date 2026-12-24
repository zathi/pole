pragma Singleton

import QtQuick
import Quickshell
import qs.services

// The only things the surfaces know about each other.
Singleton {
    id: root

    // One surface you opened at a time: "island", "launcher", "clipboard",
    // "screenshot", "quick settings", "notifications", "calendar", "power",
    // "background apps". Its owner shows it while its name is here; another one
    // opening replaces it. "settings" is a window of its own: its owner opens it
    // at page, then hides the name again.
    property string open
    // the panels that lie on the windows: the island comes above them, so that a
    // notification is not behind one
    readonly property list<string> panels: ["quick settings", "notifications", "calendar", "power"]
    property string page // where inside it, or ""
    property string output // the screen it opened on

    function follow(): void {
        output = Niri.focusedWorkspace?.output ?? Quickshell.screens[0]?.name ?? "";
    }
    function show(name: string, at: string): void {
        follow();
        page = at;
        open = name;
    }
    function hide(name: string): void {
        if (open === name)
            open = "";
    }
    function toggle(name: string): void {
        if (open === name)
            hide(name);
        else
            show(name, "");
    }

    // Who is there to open. An owner says so once, when it loads; a button that
    // opens it is enabled while offered[name] is true.
    property var offered: ({})
    function offer(name: string): void {
        offered = Object.assign({}, offered, { [name]: true });
    }

    // What borrows the island's shape: the launcher, the clipboard, a system
    // dialog. The last to ask has it, and the one before gets it back.
    property list<Guest> guests
    readonly property Guest guest: guests[guests.length - 1] ?? null

    function lend(to: Guest): void {
        takeBack(to);
        if (open === "")
            follow();
        guests = [...guests, to];
    }
    function takeBack(from: Guest): void {
        guests = guests.filter(g => g !== from);
    }

    property var hanging: ({}) // by output: true while the island is a notch. Written by the island
    // The island is set to always float, never to hang. Written by the island once
    // Phase 8 brings the choice; the dock keeps its space by it.
    property bool floats: false
    // The island at rest, in px for a screen 1080 px tall: width (ears included when it
    // hangs), height, radius, top, ear. Written by the island; the lock draws the same.
    property var resting: ({})
    property bool locked: false // written by the lock
    signal lockNow() // the power menu asks; the lock answers

    // The start is over, or there was none to show: what waits for it comes in.
    // Written by the island. Nothing waits longer than the start may take.
    property bool started: false
    Timer {
        interval: 7000
        running: !root.started
        onTriggered: root.started = true
    }

    // Screens with a dock, by name: true also while it hides itself. Written by the
    // dock; the launcher opens over it.
    property var docks: ({})

    // Pole's own recording: Date.now() when it started, or 0. Written by the
    // launcher, which also stops it when asked. niri does not see a recording of a
    // region or of a screen, so Casts.live is false in those.
    property real recording: 0
    signal stopRecording()

    // The images there are, by name, and the one on the screen, or "": full paths,
    // written by the wallpaper. Whoever offers them asks for one here.
    property list<string> wallpapers
    property string wallpaper
    signal setWallpaper(string path)
    property string lockWallpaper // only for the lock, or "" when it is the same

    // Typing on the Mod panel opens the launcher, and no key may be lost on the way: see
    // mod/TypeAhead.qml. While handing is true, who was typed on keeps the keyboard.
    property bool handing: false
    property Item heir: null // the launcher's field, once it is there: it gets the keys
    property bool drawn: false // what opened is on the screen. Written by it, on its second frame
    // Catcher hears the keys: what is heavy to build may begin, as a key that comes while
    // Pole is busy right after the keyboard moved is lost too.
    property bool heard: false
    // The stage has the keyboard itself: Catcher leaves it there. Written by the stage
    property bool seated: false
    // The last close of the stage was a choice, and it closes into what was chosen a moment
    // later. Written by the stage just before "open" changes, false again on the next opening
    property bool chosen: false
    // The panel is used and not typed on, so it needs the keyboard: way is 1 for Tab, -1
    // for Shift+Tab, 0 for a list that opened in it.
    signal reached(int way)
    signal struck() // a key was pressed: the keyboard changes hands only after a pause
    // typed before there was an heir: letters erased off the end (-1 is all), then more
    signal typed(int erased, string more)

    // The button or row that is about to change the theme, which opens from its middle.
    // Whoever changes it says so just before; without it, it comes from the bottom.
    property Item themeFrom: null

    // something you waited for is ready: the island shows the chequer once
    signal finished(string text)
    signal captured(string text) // the same for a picture, whose own sound was already heard
    // something is about to happen, an event or the rain: it stays longer. key: a new one
    // takes the place of the last with the same
    signal soon(string key, string text)
}
