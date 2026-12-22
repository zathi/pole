pragma Singleton

import Quickshell

// The island's geometry and timings, in px and ms for a 1080 px tall screen.
// They are Pole's own; "board" is Pole on livery, 02.
// "ours" marks what no board shows.
Singleton {
    readonly property int tall: 1080 // every measure is for a screen this tall
    readonly property int typeMin: 10 // type never gets smaller than this on screen

    // Modes
    readonly property int top: 12 // below the edge while it floats
    readonly property int ear: 10
    readonly property int settle: 600 // after the windows stop, before it changes shape

    // Sizes: at rest the width of a notch includes its ears
    readonly property int restWidth: 200
    readonly property int restHeight: 36
    readonly property int restRadius: 18
    readonly property int glanceWidth: 280
    readonly property int openWidth: 360
    readonly property int openHeight: 88
    readonly property int openRadius: 22

    // Rest
    readonly property int clock: 12
    readonly property int clockWeight: 500

    // The rim: livery's, except the critical one
    readonly property real criticalLine: 1.5
    readonly property real criticalGlow: 0.4 // board 02, tile 08

    // The near zone
    readonly property int near: 30
    readonly property int nearHanging: 6
    readonly property int lean: 2
    readonly property real edgeLight: 0.22
    readonly property int edgeReach: 60 // ours: how far along the outline the light goes
    readonly property int still: 4 // moving less than this
    readonly property int stillFor: 100 // for this long is stopped
    readonly property int dwell: 300
    readonly property int traceLine: 1

    // Moments
    readonly property int openHold: 5000
    readonly property int levelHold: 1500
    readonly property int heldMin: 2000 // a moment that was pushed aside comes back for at least this

    // Notification, board 02, tile 04
    readonly property int notePadding: 18
    readonly property int noteHead: 14
    readonly property int noteTitle: 36
    readonly property int noteHint: 58
    readonly property int notePoint: 5

    // Volume, board 02, tile 05
    readonly property int glancePadding: 16
    readonly property int glanceGap: 8
    readonly property int levelHeight: 6
    readonly property int levelValue: 28
    readonly property int kerbHold: 120 // the same as the wheel in the kit

    // Top of the screen
    readonly property int reserve: 35
}
