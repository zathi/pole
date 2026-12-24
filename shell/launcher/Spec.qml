pragma Singleton

import QtQuick
import Quickshell
import qs
import qs.center as Center

// The launcher's own geometry and timings, in px and ms, for a 1080 px tall
// screen. What livery draws for a command palette comes from the kit's Spec.
Singleton {
    // "launcher"
    readonly property int width: 600
    readonly property int radius: 28
    readonly property real dims: 0.35
    readonly property int stagger: 40 // between one row arriving and the next

    // movement, from the specification of the prototype "Pole motion", section 5
    readonly property int rowWait: 40 // before a new row shows
    readonly property int foldWait: 180 // after a choice, before the shape folds

    // over the dock. Its measures are from board 02
    readonly property int design: 1080 // the height every measure is for
    readonly property int dockEdge: 4
    readonly property int dockHeight: 45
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
    readonly property int thumbsWait: 1000 // after opening, for it to be still

    // The launcher and the clipboard in tiles, boards K1 to K6 of the canvas "Pole · the
    // Mod panel". They take the panel's place: as wide, and with the field where its
    // field is.
    readonly property int tileGap: 12
    readonly property int tileTop: 56 // the field
    readonly property int tileTopPadding: 20
    readonly property int tileTopIcon: 20
    readonly property int tileField: 17 // its text
    readonly property int tileRowGap: 14 // from an icon to its text
    readonly property int tilePins: 3 // columns, and more when more are pinned
    readonly property int tilePin: 112
    readonly property int tilePinIcon: 32
    readonly property int tilePinGap: 10
    readonly property int tilePinNumber: 10 // from the top
    readonly property int tileHead: 32
    readonly property int tileHeadTop: 8
    readonly property int tileRow: 52
    readonly property int tileRows: 2 // between them
    readonly property int tileWell: 36
    readonly property int tileGlyph: 18
    readonly property int tileFoot: 48
    readonly property int tileFootHides: 24 // of it, still behind the list, when its words begin
    readonly property int tileFootShows: 30 // and on the way until they are whole
    readonly property int tileSumTop: 20
    readonly property int tileAcross: 4 // wallpapers in one line
    readonly property int tilePicture: 116
    readonly property int tilePictureWidth: 218 // at the widest
    readonly property int tilePictureTop: 4
    readonly property int tileName: 10 // over a wallpaper's name
    readonly property int tileImageRow: 72
    readonly property int tileImageWidth: 100
    readonly property int tileImageHeight: 56
    readonly property int tileCode: 14
    readonly property int tilesTall: design - tilesTop(Center.Spec.layouts.mosaic.height) - centreEdge - tileTop - tileFoot - 2 * tileGap // then the list scrolls
    readonly property int tileOpening: 260
    readonly property int tileRise: 6
    readonly property real tileFrom: 0.97
    readonly property real tileDims: 0.6
    readonly property real tileDimsLight: 0.35
    readonly property int tileReach: 64 // the room a shadow has beside a list that is cut

    // where the field is, on a screen of the usual height
    function tilesTop(panel: int): int {
        return Math.round((design - panel) / 2);
    }
    // the line around a tile is livery's; the shadow is the boards', softer in light
    function tileElevation(light: bool): var {
        const shadow = light ? { y: 6, blur: 18, opacity: 0.14 } : { y: 16, blur: 40, opacity: 0.35 };
        return [...Livery.elevationFloating.filter(l => l.blur === 0),
            { x: 0, y: shadow.y, blur: shadow.blur, spread: 0, color: Qt.alpha(Dark.bgFloat, shadow.opacity) }];
    }
}
