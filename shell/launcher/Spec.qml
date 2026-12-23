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

    // over the dock. Its measures are from board 02
    readonly property int design: 1080 // the height every measure is for
    readonly property int dockEdge: 4
    readonly property int dockHeight: 44
    readonly property int dockGap: 14 // as the background apps over the paddock

    // in the middle of the screen. Ours: no board draws it yet
    readonly property int centreFrom: 130 // the width it opens from: the island at rest
    readonly property int centreEdge: 16 // from the screen, when it is very tall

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

    // old board 17, D3, an image in the clipboard; a wallpaper in the launcher too
    readonly property int imageRow: 56
    readonly property int imageWidth: 64
    readonly property int imageHeight: 40
    readonly property int imageRadius: 6

    // old board 17, D2, screenshot
    readonly property real shotDims: 0.5
    readonly property int shotPoint: 8 // at each corner of the frame
    readonly property int shotSize: 26 // the size stands this much above it
    readonly property int shotTools: 44
    readonly property int shotPadding: 6
    readonly property int shotEdge: 16
    // ours: the board draws no window list, and says nothing of keys or waits
    readonly property int shotList: 420
    readonly property int shotReach: 12 // around a corner, to take it
    readonly property int shotLeast: 8
    readonly property int shotStep: 10
    readonly property list<int> shotDelays: [0, 3, 10]
    readonly property int shotClear: 100 // for our own shapes to leave the screen

    // ours: a recorder told to stop before it began
    readonly property int recordStuck: 2000

    // ours: how much is shown and when looking for files starts
    readonly property int perGroup: 5
    readonly property int recents: 5
    readonly property int numbered: 9
    readonly property int sums: 50 // past sums it remembers
    readonly property int copyLetters: 200 // of a long text, in its row
    readonly property int copiesEvery: 60000 // looks for what is too old to keep
    readonly property int pasteWait: 150 // for the window to have the keyboard again
    readonly property int pasteTries: 7 // then it is only on the clipboard
    readonly property int fileLetters: 2
    readonly property int wallpaperLetters: 4 // of the word, to show some
    readonly property int fileWait: 30 // fd itself takes about 7
    readonly property int filesFound: 200
}
