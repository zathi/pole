pragma Singleton

import Quickshell

// The launcher's own geometry and timings, in px and ms, for a 1080 px tall
// screen. What livery draws for a command palette comes from the kit's Spec.
Singleton {
    // "launcher"
    readonly property int width: 600
    readonly property int radius: 28
    readonly property real dims: 0.35
    readonly property int stagger: 40 // between one row arriving and the next

    // old board 16, app and glyph in a row
    readonly property int icon: 24

    // old board 25, L1, pinned
    readonly property int pins: 5
    readonly property int pinHeight: 84
    readonly property int pinIcon: 36
    readonly property int pinRadius: 14
    readonly property int pinGap: 8
    // old board 25, L2, a setting's slider with its number
    readonly property int control: 200

    // ours: how much is shown and when looking for files starts
    readonly property int perGroup: 5
    readonly property int recents: 5
    readonly property int numbered: 9
    readonly property int sums: 50 // past sums it remembers
    readonly property int pasteWait: 150 // for the window to have the keyboard again
    readonly property int fileLetters: 2
    readonly property int fileWait: 120
    readonly property int filesFound: 200
}
