pragma Singleton

import Quickshell

// The panels, for a 1080 px tall screen. "board 05" and
// "board 24" are Panels and QuickEdit of the old Pole canvas, read through livery.
Singleton {
    readonly property int width: 384 // three tiles of 120 with 12 between them
    readonly property int rest: 300 // ours: how tall a list gets before it scrolls
    readonly property int ultrawide: 3000 // "Screens"

    // where the island at rest ends, floating or hanging
    readonly property int islandTop: 12
    readonly property int islandHeight: 36

    // board 05, quick settings
    // the design audit of 2026-12-23: a column of tiles
    readonly property int gap: 12
    readonly property int margin: 56 // room for the shadows, where the panel is cut
    readonly property int inset: 18 // inside a tile as wide as the panel
    readonly property int head: 68
    readonly property int avatar: 40
    readonly property int headEnd: 10 // its buttons have air of their own
    readonly property int columns: 3
    readonly property int tile: 125
    readonly property int tilePadding: 12
    readonly property int tileTextTop: 16
    readonly property int tileSide: 28 // the part of a tile that opens its page
    readonly property int sideInset: 7
    readonly property int power: 48
    readonly property int levelRow: 40
    readonly property int levelPadding: 8
    readonly property int levelIcon: 18
    readonly property int levelGap: 14
    readonly property int levelValue: 22
    readonly property int levelText: 13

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
    readonly property int noteTile: 6 // over and under the rows of a tile
    readonly property int noteSide: 16
    readonly property int noteAir: 8 // of those, inside a row, so its focus ring clears the icon
    readonly property int noteInset: 12
    readonly property int noteText: 14 // from the icon
    readonly property int noteGap: 8
    readonly property int notesHead: 14
    readonly property int count: 22
    readonly property int countPadding: 6
    readonly property int stack: 2 // more than these from one app fold into one
    readonly property int stackEdge: 8 // what shows of the ones under it
    readonly property int stackInset: 14
    readonly property int bodyLines: 2
    readonly property int groupHead: 28 // ours: the row that folds an open group

    // the power menu, the design audit's second part
    readonly property int powerTile: 72
    readonly property int powerPadding: 14

    // board 05, calendar
    readonly property int monthArrow: 36
    readonly property int dayHeight: 40
    readonly property int dayCircle: 28
    readonly property int dayDot: 4
    readonly property int dayGap: 2
    readonly property int time: 64 // the times before the titles
    readonly property int agendaRows: 5 // ours: a longer day says how many more

    // ours: the panel is gone from the screen before a colour is picked on it
    readonly property int clear: 60
}
