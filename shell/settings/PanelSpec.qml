pragma Singleton

import Quickshell

// The panel that Mod opens, drawn small: boards N2 and N3 of "Pole · the Mod panel",
// at 1 to 1 before they are fitted into the banner or a thumbnail. Every part is in
// every layout, so that it can go from one to the next; `gone` are those that are not
// seen there, and where they melt into.
Singleton {
    readonly property int radius: 10
    readonly property int wide: 468 // the largest of them
    readonly property int high: 314
    readonly property int bannerIn: 13 // free around it, in the banner
    readonly property int thumbIn: 11
    readonly property int thumb: 160
    readonly property int thumbLying: 168
    readonly property int thumbWide: 240
    readonly property int lying: 600 // a page narrower than this has them one under the other
    readonly property real shade: 0.6 // of the wallpaper behind it
    // where it comes from, as the parts of board T1
    readonly property real smaller: 0.97
    readonly property int lower: 6
    readonly property int coverWidth: 450 // the picture as it is loaded

    // [x, y, width, height]
    readonly property var layouts: ({
        mosaic: {
            size: [468, 265],
            search: [0, 0, 468, 28],
            clock: [0, 34, 152, 152], cover: [158, 34, 152, 152], list: [316, 34, 152, 152], day: [316, 34, 152, 152],
            buttons: [[0, 192, 73, 73], [79, 192, 73, 73], [158, 192, 73, 73], [237, 192, 73, 73]],
            levels: [316, 192, 152, 73], levels2: [316, 192, 152, 73],
            gone: ["day", "levels2"],
            hours: [8, 88], minutes: [8, 133], stacked: true,
            clockName: [10, 13, 55, 6],
            title: [10, 104, 55, 7], track: [10, 119, 132], play: [67, 128],
            listName: true, rows: [[10, 37], [10, 73], [10, 109]], seen: 3,
            label: [8, 58, 30, 5],
            levelNames: [[326, 206], [326, 236]], tracks: [[326, 220.5, 132], [326, 250, 132]]
        },
        wide: {
            size: [450, 314],
            search: [0, 0, 450, 28],
            clock: [0, 34, 450, 150], cover: [0, 34, 450, 150], list: [0, 278, 450, 36], day: [0, 34, 450, 150],
            buttons: [[0, 232, 108, 40], [114, 232, 108, 40], [228, 232, 108, 40], [342, 232, 108, 40]],
            levels: [0, 190, 222, 36], levels2: [228, 190, 222, 36],
            gone: ["day", "clock"],
            hours: [13, 128], minutes: [0, 128], stacked: false,
            clockName: [13, 13, 70, 5],
            title: [310, 95, 60, 7], track: [310, 111, 127], play: [365, 121],
            listName: false, rows: [[8, 8], [233, 8], [233, 8]], seen: 2,
            label: [40, 17.5, 30, 5],
            levelNames: [[10, 206], [238, 206]], tracks: [[58, 206.5, 141], [286, 206.5, 141]]
        },
        today: {
            size: [450, 288],
            search: [0, 0, 450, 28],
            clock: [0, 34, 150, 82], cover: [0, 122, 150, 124], list: [0, 252, 450, 36], day: [156, 34, 168, 212],
            buttons: [[330, 34, 57, 57], [393, 34, 57, 57], [330, 97, 57, 57], [393, 97, 57, 57]],
            levels: [330, 160, 120, 86], levels2: [330, 160, 120, 86],
            gone: ["levels2"],
            hours: [8, 63], minutes: [0, 63], stacked: false,
            clockName: [10, 12, 70, 5],
            title: [10, 76, 55, 7], track: [10, 91, 130], play: [66, 100],
            listName: false, rows: [[8, 8], [233, 8], [233, 8]], seen: 2,
            label: [8, 42, 30, 5],
            levelNames: [[340, 177], [340, 211.5]], tracks: [[340, 191, 99], [340, 225.5, 99]]
        }
    })
    // of the search
    readonly property var point: [10, 10, 8, 8]
    readonly property var words: [25, 11.5, 55, 5]
    // of the clock
    readonly property int figures: 48
    readonly property int figuresLine: 45
    readonly property int figuresLift: -7 // Qt puts them lower in their line than the board does
    readonly property real figuresTracking: -0.04
    // of the cover
    readonly property int coverShade: 75
    readonly property int playSize: 18
    readonly property real playGround: 0.2
    readonly property real played: 0.46
    // of the list: the picture of the app, then who and what
    readonly property var name: [10, 13, 55, 6]
    readonly property int app: 20
    readonly property int appRadius: 5
    readonly property var who: [27, 3, 35, 4.5]
    readonly property var what: [27, 12, 65, 4]
    // of a button: on, but for the third
    readonly property int disc: 26
    readonly property int discIn: 7
    readonly property int off: 2
    // of a level
    readonly property var levelName: [35, 4.5]
    readonly property var values: [0.64, 0.8]
    readonly property int trackHeight: 3
    readonly property int trackGap: 2
    // of the day: the hours, what is in them, and now
    readonly property var dayName: [10, 13, 30, 6]
    readonly property var hourLines: [38, 69, 100, 131, 162, 193]
    readonly property var hourLine: [26, 132]
    readonly property var events: [[28, 39.5, 130, 21], [28, 86, 130, 21], [28, 132.5, 130, 44]]
    readonly property var now: [23.5, 72, 134.5, 1.5]
}
