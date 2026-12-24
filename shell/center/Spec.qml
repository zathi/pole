pragma Singleton

import QtQuick
import Quickshell
import qs

// The Mod panel's geometry and timings, in px and ms, for a 1080 px tall screen. From
// the boards T1 to T3 of the canvas "Pole · the Mod panel".
Singleton {
    readonly property int design: 1080
    readonly property int edge: 24 // ours: the least a small screen leaves around it
    readonly property int gap: 12
    readonly property int search: 56
    readonly property int searchPadding: 20
    readonly property int searchGap: 14
    readonly property int searchCaret: 4 // the caret, and air before the hint
    readonly property int searchText: 17

    readonly property int after: 60 // what comes in the place of other tiles, after they go
    readonly property real zoom: 1.13 // of the cover while the tiles are one, 1.92 to 1.7
    readonly property real scrim: 0.6
    readonly property real scrimLight: 0.35

    // the line around a tile is livery's; the shadow is the boards', softer in light
    function elevation(light: bool): var {
        const shadow = light ? { y: 6, blur: 18, opacity: 0.14 } : { y: 16, blur: 40, opacity: 0.35 };
        return [...Livery.elevationFloating.filter(l => l.blur === 0),
            { x: 0, y: shadow.y, blur: shadow.blur, spread: 0, color: Qt.alpha(Dark.bgFloat, shadow.opacity) }];
    }

    // Where each part goes: [x, y, width, height]. The search is on top, as wide as
    // the panel; "part" is where a list opens, over what is there.
    readonly property var layouts: ({
        "mosaic": {
            width: 936, height: 530,
            time: [0, 68, 304, 304],
            cover: [316, 68, 304, 304],
            notes: [632, 68, 304, 304],
            network: [0, 384, 146, 146],
            bluetooth: [158, 384, 146, 146],
            quiet: [316, 384, 146, 146],
            night: [474, 384, 146, 146],
            levels: [632, 384, 304, 146],
            part: [0, 68, 620, 304],
            hides: ["time", "cover"]
        },
        "wide": {
            width: 900, height: 628,
            cover: [0, 68, 900, 300],
            volume: [0, 380, 444, 72],
            brightness: [456, 380, 444, 72],
            alone: [0, 380, 900, 72], // the volume, on a screen without brightness
            network: [0, 464, 216, 80],
            bluetooth: [228, 464, 216, 80],
            quiet: [456, 464, 216, 80],
            night: [684, 464, 216, 80],
            notes: [0, 556, 900, 72],
            part: [0, 68, 900, 300],
            hides: ["cover"]
        },
        "today": {
            width: 900, height: 576,
            time: [0, 68, 300, 164],
            cover: [0, 244, 300, 248],
            day: [312, 68, 336, 424],
            network: [660, 68, 114, 114],
            bluetooth: [786, 68, 114, 114],
            quiet: [660, 194, 114, 114],
            night: [786, 194, 114, 114],
            levels: [660, 320, 240, 172],
            notes: [0, 504, 900, 72],
            part: [312, 68, 336, 424],
            hides: ["day"]
        }
    })

    readonly property int padding: 20
    readonly property int partWeight: 500

    // the time
    readonly property int clockLeft: 16
    readonly property int clockStacked: 90 // from one line to the next
    readonly property int clockBottom: 12
    readonly property int clockWideBottom: 14
    readonly property int clockWideLine: 92

    // the cover, with a shade under what is written on it. The board's shade is lighter
    // higher up, where a bright cover would leave the title without contrast
    readonly property int shade: 240
    readonly property real shadeMiddle: 0.38
    readonly property real shadeMiddleOpacity: 0.62
    readonly property real shadeOpacity: 0.92
    readonly property int coverBottom: 16
    readonly property int coverGap: 14
    readonly property int coverWideRight: 24
    readonly property int coverWideBottom: 22
    readonly property int coverWideWidth: 260
    readonly property int coverWideLeft: 26
    readonly property int button: 44
    readonly property int buttonIcon: 18
    readonly property real buttonGround: 0.16

    // the switches: a round button, and an arrow that opens its list
    readonly property int round: 52
    readonly property int roundSmall: 48 // in a tile of 114
    readonly property int roundInset: 14
    readonly property int roundInsetSmall: 10
    readonly property int roundIcon: 22
    readonly property int arrow: 36
    readonly property int arrowRight: 12
    readonly property int arrowRightWide: 10
    readonly property int arrowRightSmall: 6
    readonly property int labelLeft: 16
    readonly property int labelLeftSmall: 12
    readonly property int labelRight: 10
    readonly property int labelRightSmall: 4
    readonly property int labelBottom: 16
    readonly property int labelBottomSmall: 12
    readonly property int labelWide: 78
    readonly property int small: 120 // a narrower tile is a small one

    // volume and brightness
    readonly property int levelHead: 28
    readonly property int levelGap: 2
    readonly property int levelIcon: 18
    readonly property int levelIconWide: 20
    readonly property int levelIconGap: 10
    readonly property int levelBar: 20
    readonly property int levelValue: 30
    readonly property int levelValueText: 13
    readonly property int levelName: 76
    readonly property int levelsGap: 8
    readonly property int levelsGapTall: 18
    readonly property int levelsTall: 160 // from this height the two are further apart
    readonly property int levelReach: 8 // the arrow goes this far into the padding

    // the notifications
    readonly property int noteIcon: 40
    readonly property int noteGlyph: 18
    readonly property int noteImage: 24
    readonly property int noteBottom: 10
    readonly property int noteRows: 3
    readonly property int noteStripLeft: 16
    readonly property int noteStripGap: 40
    readonly property int noteStrip: 2 // the newest, side by side

    // the day
    readonly property int hour: 62
    readonly property int dayTop: 60 // where the hours start to show
    readonly property int dayLead: 16 // from there to the first line
    readonly property int dayHours: 52 // the lines start here
    readonly property int dayEvents: 56
    readonly property int dayInset: 3
    readonly property int dayShort: 24 // the least an event takes
    readonly property int dayPoint: 10
    readonly property int dayLine: 2
    readonly property int dayWhole: 28 // an event of the whole day
    readonly property int dayWholes: 2 // of them, at most

    // a list that opens in the place of other tiles
    readonly property int partPadding: 12
    readonly property int partHead: 48
    readonly property int partClose: 40
    readonly property int partRow: 60
    readonly property int partGap: 4
    readonly property int partTop: 8
    readonly property int partText: 15

    // With the island off, what it would say: a card in the corner of the screen, as on
    // the same boards. It is taller only for what does not fit.
    readonly property int cornerEdge: 16
    readonly property int cornerClose: 170 // before the others take the place of one that left
    readonly property real rim: 0.45 // of the colour of an invite, or of what is critical
    readonly property int glow: 18
    readonly property real glowOpacity: 0.18
    readonly property int cornerShadow: 64 // room for its shadow
    readonly property int cardWidth: 380
    readonly property int cardHeight: 56
    readonly property int cardLeft: 8 // and over and under what is on it
    readonly property int cardRight: 20
    readonly property int cardText: 14
    readonly property int cardLines: 2 // under the name
    readonly property int levelCardWidth: 320
    readonly property int levelCardPadding: 20
    readonly property int levelCardGap: 14
}
