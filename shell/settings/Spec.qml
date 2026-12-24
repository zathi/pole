pragma Singleton

import QtQuick
import Quickshell
import qs

// The settings window's geometry, in px. From the boards of the Settings canvas unless a line says otherwise; "ours" marks what no board shows.
Singleton {
    // Window
    readonly property int width: 1200
    readonly property int height: 760
    readonly property int minWidth: 960
    readonly property int minHeight: 640
    readonly property int minColumn: 640 // ours: in a column of niri's
    readonly property int anySize: 16777215 // what Qt takes for no limit
    readonly property int corner: 12 // ours: where a drag resizes it
    readonly property int fold: 1000 // narrower, the menu is only icons
    readonly property int margin: 12 // around the panels, and between them
    // the window under the cards, which in light are bgPanel
    readonly property color ground: Livery.theme === "light" ? Livery.bgGround : Livery.bgPanel
    // what a control in a card is cut out of: the colour a card has where the light does not reach
    readonly property color card: Livery.theme === "light" ? Livery.bgPanel : Livery.bgGroup
    readonly property int bleed: 4 // ours: room for a focus ring at the edge of what scrolls

    // Menu
    readonly property int menu: 252
    readonly property int menuPadding: 8
    readonly property int menuRow: 10 // before the icon, and between it and the name
    readonly property int menuProfile: 52
    readonly property int menuPicture: 36
    readonly property int menuVisor: 6
    readonly property int menuVisorIn: 9
    readonly property int menuVisorTop: 8
    readonly property int menuSearchTop: 6
    readonly property int menuSearchBottom: 2
    readonly property int menuGroup: 26
    readonly property int menuPlace: 31 // a page, so that all of them are seen at once
    readonly property int menuHit: 48
    readonly property int menuLine: 13
    readonly property int menuState: 96 // ours: a longer one is cut
    readonly property int menuIcon: 18
    readonly property int menuIcons: 56 // narrow
    readonly property int menuIconsPadding: 10
    readonly property int menuIconsLine: 20
    readonly property real menuBehind: 0.35 // under the profiles
    readonly property int profilesPadding: 6
    readonly property int profilesRadius: Livery.radiusCard

    // Page
    readonly property int twoColumns: 700 // ours: narrower, one column
    readonly property int tabPadding: 14
    readonly property int gap: 24
    readonly property int cardHead: 40
    readonly property int rowPadding: 8
    readonly property int rowLeast: 50
    readonly property int rowLeastSub: 44 // one that depends on the row above
    readonly property int rowSub: 16 // and how far in it is
    readonly property int rowLeastText: 56
    readonly property int rowWords: 120 // ours: with less room than this the control goes under them
    readonly property int orderRow: 44
    readonly property int orderNumber: 12
    readonly property int gripIcon: 16
    readonly property int levelWidth: 200 // ours
    readonly property int tileLeast: 92
    readonly property int tilePadding: 14
    readonly property int tileIcon: 20
    readonly property int point: 6
    readonly property int factRow: 38
    readonly property int powerRow: 64
    readonly property int bigToggleWidth: 64
    readonly property int bigToggleKey: 28
    readonly property real powerOff: 0.7 // the rest of a page that is off, over the colours of what is disabled
    readonly property real widePart: 1.35 // the first column, where it needs more, to 1 of the second

    // Thumbnails
    readonly property int thumbPadding: 8
    // a theme from close by: its ground, a sheet that runs off it, and letters
    readonly property int thumbTheme: 96
    readonly property int themeSheetIn: 14
    readonly property int themeSheetX: 10
    readonly property int themeSheetY: 8
    readonly property int themeLetters: 30
    readonly property int themeLettersLine: 33
    readonly property real themeLettersTracking: -0.04
    readonly property var themeLines: [0.72, 0.44]
    readonly property int themeLinesGap: 6
    readonly property int thumbShape: 88
    readonly property int thumbFoot: 44
    readonly property int thumbFootText: 56
    readonly property int thumbRadio: 14
    readonly property int themeIslandTop: 6
    readonly property int shapeIslandTop: 8
    readonly property int shapeIslandWidth: 58
    readonly property int shapeIslandHeight: 15
    readonly property int shapeWindowIn: 10
    readonly property int shapeWindowGap: 7

    // Preview: a picture, and a foot with what it says and what it does
    readonly property int stage: 248
    readonly property int stageScreens: 264
    readonly property int stageSide: 400 // beside the settings: how wide
    readonly property int stageSideLess: 360 // with the menu folded
    readonly property int uprightTop: 72 // there, from the top to what is drawn
    readonly property int volumeWide: 112
    readonly property int signalWide: 280
    readonly property int signalTop: 110
    readonly property int markWide: 240
    readonly property int markTop: 100
    readonly property real screensTall: 0.6 // of the preview; the name of the screen is under it
    readonly property int restIn: 24 // the window that rests under the island
    readonly property int restTop: 128
    readonly property int restBottom: 168
    readonly property int samplesTall: 518 // the two windows, one over the other
    readonly property int samplesUnder: 94 // at least, for the shelf
    readonly property int samplesWhole: 300 // a lower window has fewer lines
    readonly property var sampleTallLines: [0.84, 0.76, 0.9, 0.62, 0.8, 0.88, 0.54]
    readonly property int besideLeast: 400 // ours: with less than this for the settings, it goes on top

    // Where the preview goes, drawn
    readonly property int placeTall: 116
    readonly property real placeMenu: 0.18
    readonly property int placeGap: 6
    readonly property int placeStage: 42
    readonly property real placePart: 0.42
    readonly property int foot: 52
    readonly property int footLeft: 20
    readonly property int footRight: 10
    readonly property int footSave: 72
    readonly property int heroPadding: 24
    readonly property int heroLabelTop: 20
    readonly property int heroName: 96
    readonly property int heroNameLeast: 32 // ours: then it is cut
    readonly property int heroRise: 18 // ours: from the bottom to a title with nothing under it
    readonly property real heroBearing: 0.05 // of the size: the room a letter keeps on its left
    readonly property real heroRing: 0.68 // of the size
    readonly property real heroRingLine: 0.097
    readonly property real heroLightWide: 0.9 // of the picture
    readonly property real heroLightTall: 1.3
    readonly property real heroLightAt: 0.85
    readonly property real heroLightEnd: 0.7
    readonly property real heroMiddle: 0.45
    readonly property real grain: 0.45 // ours: at its full strength the ground is as light as the cards
    readonly property real heroShadeTop: 0.16
    readonly property real heroShadeMiddle: 0.36
    readonly property real heroShadeBottom: 0.9

    // The screen it draws, with your changes on it: ours
    readonly property int deskLeast: 760 // the pills side by side; narrower, they get smaller
    readonly property int deskGap: 6
    readonly property int dayWarmth: 6500 // kelvin, what a screen is without the night light
    readonly property real warmthPart: 0.0001 // of the night colour over the picture, for each kelvin less
    readonly property var offPills: [150, 184, 190]
    readonly property int deskWords: 72 // from the window's edge to its lines
    readonly property var deskLines: [0.5, 0.72, 0.34]
    readonly property int deskShow: 1600 // ms, a window over what hides from it
    readonly property int deskPause: 500 // ms, before a notification comes
    readonly property int hand: 12 // the pointer, as a point
    readonly property int handAway: 140 // from the middle, where it comes from
    readonly property int handFrom: 150 // and from the top
    readonly property int handLow: 20 // under the clock
    readonly property int glimpseWidth: 116 // a window over the dock
    readonly property int glimpseHeight: 64
    readonly property int glimpsePadding: 8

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

    // Appearance: windows in the theme
    readonly property int sampleTop: 60
    readonly property int sampleHeight: 128
    readonly property int sampleGap: 8
    readonly property real samplePart: 0.645 // of the two, the first one
    readonly property int sampleLeast: 700 // ours: a narrower banner leaves out what is at its right
    readonly property var sampleLines: [0.78, 0.64]
    readonly property var sampleOther: [0.6, 0.88, 0.72, 0.8, 0.4]
    readonly property int sampleLine: 5
    readonly property int themeLine: 4

    // Sound: the volume in the banner
    readonly property int volumeTop: 46
    readonly property int volumeBar: 64
    readonly property int volumeGap: 6
    readonly property int volumeStep: 2 // ours: for one notch of the wheel
    readonly property int notch: 120 // what Qt calls one notch

    // Network: how strong it is
    readonly property int signal: 220
    readonly property int signalRow: 20 // in the list of networks
    readonly property int signalLine: 10 // ours
    readonly property int networkTop: 56

    // The island it draws: its own sizes
    readonly property int islandTop: 12
    readonly property int ear: 10
    readonly property int restWidth: 130
    readonly property int restHeight: 36
    readonly property int restRadius: 18
    readonly property int openWidth: 360
    readonly property int openHeight: 88
    readonly property int openRadius: Livery.radiusCard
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
    readonly property int hoursStep: 15 // ours: minutes, for the ends of a time of the day
    readonly property int profilePadding: 9
    readonly property int profileRing: 16

    // niri's config, and the lists on the right of a row: ours
    readonly property int includes: 8 // how deep niri's config may include others
    readonly property int pickWidth: 150

    // Displays: ours, but for the dot grid and the lit edge
    readonly property int screenIslandWidth: 40
    readonly property int screenIslandHeight: 11
    readonly property int screensSide: 20 // beside the settings, from the edge to them
    readonly property int screenGap: 4 // between two that touch
    readonly property real screensPart: 0.76 // of their place, so there is room to drag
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
    readonly property int appIcon: 72 // in the banner
    readonly property int mark: 180 // livery's, in the banner
    readonly property int markRight: 40
    readonly property int aboutRise: 44
    readonly property int meterWidth: 110
    readonly property int meterEvery: 3000 // ms
    readonly property int valueWidth: 92
    readonly property int generations: 6
    readonly property int cities: 5 // found at once: ours

    // First run: board 21 of the old Pole, unless it says ours
    readonly property int welcomeFor: 1080 // the height of screen these are for
    readonly property int welcomeTop: 62
    readonly property int welcomeWidth: 440
    readonly property int welcomeRadius: Livery.radiusCard
    readonly property int welcomePadding: 24
    readonly property int welcomeTitle: 22
    readonly property int welcomeStep: 28
    readonly property int pickLine: 2

    // Motion: the easing, drawn
    readonly property int curveTop: 40
    readonly property int curveRight: 40
    readonly property int curveWidth: 240
    readonly property int curveHeight: 128
    readonly property int curveDash: 4
    readonly property real curveLine: 1.5
    readonly property int curveDot: 12
}
