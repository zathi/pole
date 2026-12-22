pragma Singleton

import Quickshell

// The settings window's geometry, in px. From , unless a
// line says otherwise; "ours" marks what no board shows.
Singleton {
    // Window
    readonly property int width: 1200
    readonly property int height: 760
    readonly property int minWidth: 960
    readonly property int minHeight: 640
    readonly property int minColumn: 640 // ours: in a column of niri's
    readonly property int anySize: 16777215 // what Qt takes for no limit
    readonly property int corner: 12 // ours: where a drag resizes it
    readonly property int fold: 900 // ours: narrower than this the sidebar keeps only its icons

    // Sidebar
    readonly property int sidebar: 248
    readonly property int sidebarPaddingX: 12 // Pole on livery, Settings
    readonly property int sidebarPaddingY: 20

    // Page
    readonly property int padding: 40 // Pole on livery, Settings
    readonly property int gap: 24
    readonly property int labelGap: 10
    readonly property int titleGap: 8
    readonly property int deltaWidth: 720 // ours: a narrower row of choices leaves out what changed
    readonly property int empty: 160 // ours: the height of "nothing matches"

    // Hero
    readonly property int hero: 280
    readonly property int heroPadding: 20
    readonly property int heroLines: 3 // ours
    readonly property real heroShade: 0.55 // where the ground under its caption starts
    readonly property real heroShadeOpacity: 0.85

    // The island it draws: its own sizes
    readonly property int islandTop: 12
    readonly property int ear: 10
    readonly property int restWidth: 130
    readonly property int restHeight: 36
    readonly property int restRadius: 18
    readonly property int openWidth: 360
    readonly property int openHeight: 88
    readonly property int openRadius: 22
    readonly property int line: 1
    readonly property int dash: 3
    readonly property int labelBeside: 16
    readonly property int openPadding: 18

    // Power: the minutes without touching anything, on a line
    readonly property int awayMinutes: 30
    readonly property int awayTick: 12
    readonly property int awayWidth: 360

    // What niri needs, as lines to copy: ours
    readonly property int includes: 8 // how deep niri's config may include others
    readonly property int codePadding: 16
    readonly property int pickWidth: 200

    // Displays: ours, but for the dot grid and the lit edge
    readonly property real screensPart: 0.62 // of the hero, so there is room to drag
    readonly property int gridStep: 20
    readonly property int gridDot: 1
    readonly property int edgeLight: 2
    readonly property int magnet: 12 // where edges and middles pull
    readonly property int shareLeast: 100 // of an edge, in the screens' own px

    // Keyboard: what niri does when its config says nothing
    readonly property int repeatDelay: 600
    readonly property int repeatRate: 25

    // Keybinds: ours
    readonly property int statusWidth: 84
    readonly property real capScale: 2.4 // the big keycaps
    readonly property int capGap: 10
    readonly property int recorder: 420
    readonly property int recorderKeys: 96

    // Privacy, apps, about and profiles: ours
    readonly property int hourWidth: 88
    readonly property int nameWidth: 200
    readonly property int mark: 112 // livery's, in the hero
    readonly property int meterWidth: 160
    readonly property int meterEvery: 3000 // ms
    readonly property int valueWidth: 148
    readonly property int generations: 6
    readonly property int chips: 640 // the line of what a profile changes

    // Motion: the easing, drawn
    readonly property int curveWidth: 320
    readonly property int curveHeight: 128
    readonly property int curveDash: 4
    readonly property real curveLine: 1.5
    readonly property int curveDot: 12
}
