pragma Singleton

import Quickshell

// The panels, for a 1080 px tall screen. "board 05" and
// "board 24" are Panels and QuickEdit of the old Pole canvas, read through livery.
Singleton {
    readonly property int width: 380
    readonly property int rest: 300 // ours: how tall a list gets before it scrolls
    readonly property int ultrawide: 3000 // "Screens"

    // where the island at rest ends, floating or hanging
    readonly property int islandTop: 12
    readonly property int islandHeight: 36

    // board 05, quick settings
    readonly property int tile: 60
    readonly property int tilePadding: 14
    readonly property int tileTextGap: 3
    readonly property int tileSide: 28 // the part of a tile that opens its page
    readonly property int level: 80 // the name before a slider
    readonly property int cover: 40
    readonly property int coverSource: 80
    readonly property int profile: 28

    // board 24, edit in place
    readonly property int grip: 3 // one of its six dots
    readonly property int gripGap: 3
    readonly property int gripReach: 24 // where it can be taken
    readonly property int editButton: 22
    readonly property int editInset: 6

    // board 05, notification centre
    readonly property int noteGap: 4
    readonly property int stack: 2 // more than these from one app fold into one
    readonly property int stackEdge: 8 // what shows of the ones under it
    readonly property int stackInset: 10
    readonly property int bodyLines: 2
    readonly property int groupHead: 28 // ours: the row that folds an open group

    // board 05, calendar
    readonly property int dayHeight: 40
    readonly property int dayCircle: 28
    readonly property int dayDot: 4
    readonly property int dayGap: 2
    readonly property int time: 56 // the times before the titles
    readonly property int agendaRows: 5 // ours: a longer day says how many more

    // ours: the panel is gone from the screen before a colour is picked on it
    readonly property int clear: 60
}
