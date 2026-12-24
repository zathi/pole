pragma Singleton

import Quickshell

// The system dialogs' own geometry and timings, in px and ms, for a 1080 px tall
// screen. "Board 17" and "37" are the old Pole's System dialogs and Share your
// screen. "ours" is on neither.
Singleton {
    // every dialog that comes from the island: board 17
    readonly property int width: 420
    readonly property int radius: 28
    readonly property int padding: 20
    readonly property int gap: 16
    // who asks: the design audit, G (2026-12-23)
    readonly property int well: 52
    readonly property int wellIcon: 22
    readonly property int wellGap: 16
    readonly property int titleGap: 4

    // the password: board 17, D1, and the design audit, G
    readonly property real dims: 0.55
    readonly property int fieldHeight: 56
    readonly property int fieldPadding: 20
    readonly property int submit: 40
    readonly property int submitInset: 8
    readonly property int dot: 7
    readonly property int dotGap: 8
    readonly property int sentence: 2 // lines, before Details opens by itself
    readonly property int flash: 600 // ours: how long the red rim stays
    readonly property int silent: 3 // ours: failures in a row that never asked for anything

    // pairing: board 17, D6
    readonly property int code: 32
    readonly property real codeTracking: 0.12
    readonly property int patience: 30000

    // sharing: board 37
    readonly property int shareWidth: 640
    readonly property int screens: 2 // in a row
    readonly property int screenHeight: 150
    readonly property int windows: 3
    readonly property int windowHeight: 96
    readonly property int pictureRadius: 12
    readonly property int pictureGap: 14
    readonly property int pictureLine: 2
    readonly property int pictureGlyph: 20
    readonly property int pictureIcon: 40 // ours: until the picture arrives
    readonly property int shareTall: 450 // ours: three rows of windows, then it scrolls
}
