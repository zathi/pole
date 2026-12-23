pragma Singleton

import Quickshell

// The timings of Mod and of its keyboard, in ms. The panel has its own Spec, in center.
Singleton {
    // Held longer than this, Mod was held and not tapped. What was used meanwhile
    // counts more: see native/mod/mod.c. Ours, until it is tried by hand.
    readonly property int tap: 400
    readonly property int tries: 5 // times the helper may end without ever starting
    readonly property int handing: 1000 // the most the panel waits for the launcher
    readonly property int late: 100 // the longest the panel waits for the keyboard to be heard
    readonly property int quiet: 400 // without a key, before the keyboard changes hands
    readonly property int last: 300 // the keys still on their way when the launcher has the keyboard
}
