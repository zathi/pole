pragma Singleton

import Quickshell

// The Mod panel's own geometry and timings, in px and ms, for a 1080 px tall
// screen. The panel here is a stand-in: its look is still being drawn.
Singleton {
    readonly property int design: 1080 // the height every measure is for
    readonly property int width: 640
    readonly property int height: 320
    readonly property int radius: 28

    // Held longer than this, Mod was held and not tapped. What was used meanwhile
    // counts more: see native/mod/mod.c. Ours, until it is tried by hand.
    readonly property int tap: 400
    readonly property int tries: 5 // times the helper may end without ever starting
    readonly property int handing: 1000 // the most the panel waits for the launcher
    readonly property int quiet: 400 // without a key, before the keyboard changes hands
    readonly property int last: 300 // the keys still on their way when the launcher has the keyboard
}
