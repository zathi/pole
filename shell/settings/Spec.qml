pragma Singleton

import QtQuick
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
    readonly property int fold: 1000 // boards A1 to A6 fold it at 960; 0 never folds it

    // Sidebar
    readonly property int sidebar: 248
    readonly property int sidebarPadding: 12 // from here on boards A1 to A6, Pole settings
    readonly property int sidebarGroup: 30
    readonly property int sidebarText: 10
    readonly property int sidebarPoint: 6
    readonly property int sidebarHint: 96 // ours
    readonly property int sidebarIconsPadding: 14
    readonly property int sidebarIconsPoint: 9 // left of the button
    readonly property int sidebarLine: 13

    // Page
    readonly property int padding: 40 // Pole on livery, Settings
    readonly property int pageTop: 24
    readonly property int pageBottom: 32
    readonly property int sectionGap: 20
    readonly property int gap: 24
    readonly property int labelGap: 10
    readonly property int deltaWidth: 720 // ours: a narrower row of choices leaves out what changed

    // Hero
    readonly property int hero: 280
    readonly property int heroSmall: 148 // scrolled
    readonly property int heroUnder: 10 // the ground goes on this far under it
    readonly property int heroPadding: 24
    readonly property int heroBottom: 14
    readonly property int heroLabelTop: 20
    readonly property int heroName: 116 // livery's largest is 96
    readonly property int heroValue: 168
    readonly property int heroProfile: 124
    readonly property int heroNameSmall: 40
    readonly property int heroNameLeast: 32 // ours: then it is cut
    readonly property int heroRise: 58
    readonly property int heroValueRise: 58 // ours: board A3 has 78, with nothing under it either way
    readonly property int heroRiseSmall: 18
    readonly property real heroBearing: 0.05 // of the size: the room a letter keeps on its left
    readonly property real heroRing: 0.68 // of the size
    readonly property real heroRingLine: 0.097
    readonly property real heroLightWide: 0.9 // of the banner
    readonly property real heroLightTall: 1.3
    readonly property real heroLightAt: 0.85
    readonly property real heroMiddle: 0.45
    readonly property real heroShadeTop: 0.16
    readonly property real heroShadeMiddle: 0.36
    readonly property real heroShadeBottom: 0.9

    // The screen it draws, with your changes on it: ours
    readonly property int deskLeast: 760 // the pills side by side; narrower, they get smaller
    readonly property int deskGap: 6
    readonly property int deskWords: 72 // from the window's edge to its lines
    readonly property var deskLines: [0.5, 0.72, 0.34]
    readonly property int deskShow: 1600 // ms, a window over what hides from it
    readonly property int deskPause: 500 // ms, before a notification comes

    // Wallpaper, clock, capture and windows: ours
    readonly property int pictureLeast: 200
    readonly property real pictureTall: 0.5625
    readonly property int pictureGap: 12
    readonly property int monthDay: 34
    readonly property real framePart: 0.7 // of the banner
    readonly property int arrow: 22
    readonly property int niriGaps: 16 // what niri does when its config says nothing
    readonly property int niriRing: 4
    readonly property color niriRingColor: "#7fc8ff"

    // Appearance: a window in the theme
    readonly property int sampleRight: 32
    readonly property int sampleTop: 62
    readonly property int sampleWidth: 184
    readonly property int sampleHeight: 116
    readonly property int sampleLeast: 800 // ours: a narrower banner leaves it out
    readonly property var sampleLines: [0.82, 0.64]
    readonly property int sampleLine: 5
    readonly property real sampleButton: 0.38
    readonly property int sampleButtonHeight: 18

    // Sound: the volume in the banner
    readonly property int volumeRise: 58 // ours: at 80, the board's, the number touches its label
    readonly property int volumeBottom: 62
    readonly property int volumeBar: 8
    readonly property int volumeStep: 2 // ours: for one notch of the wheel
    readonly property int notch: 120 // what Qt calls one notch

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
    readonly property int openPadding: 18
    readonly property int besideGap: 10

    // Power: the minutes without touching anything, on a line
    readonly property int awayMinutes: 30
    readonly property real awayPart: 0.88 // ours: the rest of the line leads to never
    readonly property int awayLine: 2
    readonly property int awayMark: 3
    readonly property int awayMarkHeld: 5 // ours
    readonly property int awayTall: 20
    readonly property int awayLabel: 22
    readonly property int profilePadding: 9
    readonly property int profileRing: 16

    // What niri needs, as lines to copy: ours
    readonly property int includes: 8 // how deep niri's config may include others
    readonly property int codePadding: 16
    readonly property int pickWidth: 200

    // Displays: ours, but for the dot grid and the lit edge
    readonly property real screensPart: 0.72 // of their place, so there is room to drag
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
    readonly property int appIcon: 72 // in the banner, and smaller as it shrinks
    readonly property int appIconSmall: 44
    readonly property int saveGap: 20 // from the save bar to the window's edge
    readonly property int mark: 112 // livery's, in the hero
    readonly property int meterWidth: 160
    readonly property int meterEvery: 3000 // ms
    readonly property int valueWidth: 148
    readonly property int generations: 6

    // First run: board 21 of the old Pole, unless it says ours
    readonly property int welcomeFor: 1080 // the height of screen these are for
    readonly property int welcomeTop: 62
    readonly property int welcomeWidth: 440
    readonly property int welcomeRadius: 24
    readonly property int welcomePadding: 24
    readonly property int welcomeTitle: 22
    readonly property int welcomeStep: 28
    readonly property int welcomeKeys: 4 // ours: how many show before "and more"
    readonly property int pickLine: 2
    readonly property int shapeScreen: 64
    readonly property int shapeTop: 8
    readonly property int shapeTall: 12
    readonly property int shapeIsland: 70
    readonly property int shapeNotch: 76

    // Motion: the easing, drawn
    readonly property int curveTop: 40
    readonly property int curveRight: 40
    readonly property int curveWidth: 240
    readonly property int curveHeight: 128
    readonly property int curveDash: 4
    readonly property real curveLine: 1.5
    readonly property int curveDot: 12
}
