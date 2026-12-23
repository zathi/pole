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

    readonly property int opening: 260
    readonly property int stagger: 30 // between one group of tiles and the next
    readonly property int rise: 6
    readonly property real from: 0.97
    readonly property real scrim: 0.6
    readonly property real scrimLight: 0.35

    // the line around a tile is livery's; the shadow is the boards', softer in light
    function elevation(light: bool): var {
        const shadow = light ? { y: 6, blur: 18, opacity: 0.14 } : { y: 16, blur: 40, opacity: 0.35 };
        return [...Livery.elevationFloating.filter(l => l.blur === 0),
            { x: 0, y: shadow.y, blur: shadow.blur, spread: 0, color: Qt.alpha(Dark.bgFloat, shadow.opacity) }];
    }

    // Where each part goes: [x, y, width, height, group]. The search is on top, as wide as
    // the panel; "part" is where a list opens, over what is there.
    readonly property var layouts: ({
        "mosaic": {
            width: 936, height: 530,
            time: [0, 68, 304, 304, 0],
            cover: [316, 68, 304, 304, 1],
            notes: [632, 68, 304, 304, 2],
            network: [0, 384, 146, 146, 3],
            bluetooth: [158, 384, 146, 146, 3],
            quiet: [316, 384, 146, 146, 3],
            night: [474, 384, 146, 146, 3],
            levels: [632, 384, 304, 146, 3],
            part: [0, 68, 620, 304, 0],
            hides: ["time", "cover"]
        },
        "wide": {
            width: 900, height: 628,
            cover: [0, 68, 900, 300, 0],
            volume: [0, 380, 444, 72, 2],
            brightness: [456, 380, 444, 72, 2],
            alone: [0, 380, 900, 72, 2], // the volume, on a screen without brightness
            network: [0, 464, 216, 80, 3],
            bluetooth: [228, 464, 216, 80, 3],
            quiet: [456, 464, 216, 80, 3],
            night: [684, 464, 216, 80, 3],
            notes: [0, 556, 900, 72, 4],
            part: [0, 68, 900, 300, 0],
            hides: ["cover"]
        },
        "today": {
            width: 900, height: 576,
            time: [0, 68, 300, 164, 0],
            cover: [0, 244, 300, 248, 1],
            day: [312, 68, 336, 424, 1],
            network: [660, 68, 114, 114, 2],
            bluetooth: [786, 68, 114, 114, 2],
            quiet: [660, 194, 114, 114, 2],
            night: [786, 194, 114, 114, 2],
            levels: [660, 320, 240, 172, 3],
            notes: [0, 504, 900, 72, 4],
            part: [312, 68, 336, 424, 0],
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

    // With the island off, what it would say: a card in the corner of the screen. From the
    // boards P8 and P9 of the same canvas.
    readonly property int cornerEdge: 12
    readonly property int cornerSlide: 24 // it comes in from this far
    readonly property int cardWidth: 380
    readonly property int cardHeight: 72
    readonly property int cardLeft: 14
    readonly property int cardRight: 16
    readonly property int cardIcon: 44
    readonly property int tallWidth: 124 // the volume and the brightness, upright
    readonly property int tallHeight: 196
    readonly property int tallPadding: 12
    readonly property int tallGap: 10 // under the number
    readonly property int tallIcon: 18
    readonly property int tallIconGap: 6
    readonly property int sectorGap: 4
    readonly property int sectorRadius: 10
}
