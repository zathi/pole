pragma Singleton

import Quickshell

// The launcher as it opens, drawn small in each of its looks: boards K8 and K9 of
// "Pole · the Mod panel", at 1 to 1 before they are fitted. [x, y, width, height]
Singleton {
    readonly property int stage: 268 // the banner that the scales below are for
    readonly property int bannerIn: 20 // free at each side of it
    readonly property int thumbIn: 14
    readonly property int thumb: 148
    readonly property int thumbWide: 200
    readonly property int thumbLying: 120
    readonly property int lying: 600 // a page narrower than this has them one under the other
    readonly property real shade: 0.5 // of the wallpaper behind it

    readonly property var looks: ({
        current: {
            tiles: false, size: [600, 364], banner: 0.66, thumb: 0.33,
            radius: 28, pinRadius: 12, rowRadius: 10,
            search: [0, 0, 600, 55], glyph: [18, 20], hint: [48, 18], hintSize: 15,
            line: [0, 55, 600, 1], line2: [0, 323, 600, 1],
            pinned: [16, 64],
            pins: [[6, 90, 111, 84], [125, 90, 111, 84], [244, 90, 111, 84]], app: [40, 16], appSize: 30, name: 55, nameSize: 12,
            list: [0, 178, 600, 145], label: [16, 0], small: 11,
            rows: [[6, 26, 588, 36], [6, 64, 588, 36], [6, 102, 588, 36]],
            square: [4, 0, 36, 36], icon: [10, 10], iconSize: 16, word: [46, 8], wordSize: 13, when: [500, 8],
            foot: [0, 324, 600, 40], signs: [16, 10], esc: [524, 10], footSize: 12
        },
        tiles: {
            tiles: true, size: [936, 452], banner: 0.51, thumb: 0.27,
            radius: 20, pinRadius: 20, rowRadius: 12,
            search: [0, 0, 936, 56], glyph: [20, 18], hint: [54, 18], hintSize: 17,
            line: [0, 56, 936, 1], line2: [0, 404, 936, 1],
            pinned: [20, 68],
            pins: [[0, 68, 304, 112], [316, 68, 304, 112], [632, 68, 304, 112]], app: [136, 22], appSize: 32, name: 68, nameSize: 14,
            list: [0, 192, 936, 200], label: [20, 14], small: 13,
            rows: [[12, 40, 912, 50], [12, 92, 912, 50], [12, 144, 912, 50]],
            square: [8, 7, 36, 36], icon: [9, 9], iconSize: 18, word: [58, 15], wordSize: 15, when: [796, 15],
            foot: [0, 404, 936, 48], signs: [20, 14], esc: [846, 14], footSize: 13
        }
    })
    // a pinned app of the one piece where it has light: its circle, and no plate
    readonly property var well: ({ at: [33.5, 8, 44, 44], app: [41.5, 16], appSize: 28, name: 58 })
    readonly property int glyph: 20
    readonly property int line: 20 // of the words
    // in a thumbnail the words are bars and the glyphs are points
    readonly property int bar: 9
    readonly property int letter: 7
    readonly property int point: 16
    readonly property int pointRadius: 5

    // only a sample: glyph, words, and when it was opened
    readonly property var pins: [["web", "Browser"], ["terminal", "Terminal"], ["folder", "Files"]]
    readonly property var recent: [["file", "budget.ods", "2 h ago"], ["sound", "Music", "Yesterday"], ["image", "Photos", "3 days ago"]]
    readonly property int marked: 0 // the row that Enter opens

    // the search with words in it, in tiles: boards K2 and K5
    readonly property int wide: 936
    readonly property int field: 56
    readonly property int gap: 12
    readonly property int radius: 20
    readonly property int row: 52
    readonly property int rowRadius: 12
    readonly property int rowGap: 2
    readonly property int title: 32
    readonly property int top: 8
    readonly property int bottom: 12
    readonly property int square: 36
    readonly property int squareRadius: 10
    readonly property int inset: 20
    readonly property int abreast: 2 // the groups, in a banner that is not upright: all have to be seen
}
