pragma Singleton

import Quickshell
import qs

// The island's geometry and timings, in px and ms for a 1080 px tall screen.
// They are Pole's own; "board" is Pole on livery, 02.
// "ours" marks what no board shows.
Singleton {
    readonly property int tall: 1080 // every measure is for a screen this tall
    readonly property int typeMin: 10 // type never gets smaller than this on screen

    // Modes
    readonly property int top: 12 // below the edge while it floats
    readonly property int ear: 10
    readonly property int settle: 600 // after the windows stop, before it changes shape

    // Sizes: at rest the width of a notch includes its ears
    readonly property int restWidth: 130 // shorter than the board
    readonly property int restHeight: 36
    readonly property int restRadius: 18
    readonly property int glanceWidth: 280
    readonly property int openWidth: 360
    readonly property int openHeight: 88
    readonly property int openRadius: Livery.radiusCard

    // Rest
    readonly property int clock: 14 // the board has 12
    readonly property int clockSlack: 4 // ours: this close to it is on it
    readonly property int clockWeight: 500

    // The rim: livery's, except the critical one
    readonly property int fine: 4 // ours: how many times larger the outline is drawn
    readonly property real criticalLine: 1.5
    readonly property real criticalGlow: 0.4 // board 02, tile 08

    // The near zone
    readonly property int near: 30
    readonly property int nearHanging: 6
    readonly property int lean: 2
    readonly property real edgeLight: 0.22
    readonly property int edgeReach: 60 // ours: how far along the outline the light goes
    readonly property int still: 4 // moving less than this
    readonly property int dwell: 300
    readonly property int traceLine: 1

    // Moments
    readonly property int openHold: 5000
    readonly property int cards: 3 // in the corner at once
    readonly property int heldMin: 2000 // a moment that was pushed aside comes back for at least this

    // Notification, board 02, tile 04
    readonly property int notePadding: 18
    // the design audit, 2026-12-23: the same face here, in the corner and in both panels
    readonly property int noteIcon: 40
    readonly property int noteImage: 24
    readonly property int notePoint: 10 // the cut around it included
    readonly property int notePointCut: 2
    readonly property int notePointOut: 3 // past the corner of the icon
    readonly property int noteGap: 14
    readonly property int noteLines: 2 // under the title

    // Volume, board 02, tile 05
    readonly property int glancePadding: 16
    readonly property int glanceGap: 8
    readonly property int levelHeight: 6
    readonly property int levelValue: 28
    readonly property int kerbHold: 120 // the same as the wheel in the kit

    // The full island: board 03 unless a line says otherwise
    readonly property int fullWidth: 640
    readonly property int fullHeight: 400
    readonly property int fullHeightNow: 300
    readonly property int fullHeightSpace: 360
    function fullHeightOf(page: string): int {
        return page === "music" ? fullHeightNow : page === "space" ? fullHeightSpace : fullHeight;
    }
    readonly property int fullRadius: 28
    readonly property int fullPadding: 24
    readonly property int tabsTop: 14
    readonly property int pageTop: 68 // under the tab row
    readonly property int leaveSlack: 24 // ours: the pointer may go this far out
    readonly property int leaveFor: 400 // ours: and come back within this long

    // Your space, design audit of 2026-12-23; these four from the top of the page
    readonly property int timeTop: 30
    readonly property int rulerTop: 140
    readonly property int hoursTop: 158
    readonly property int actionsTop: 196
    readonly property int next: 224
    readonly property int nextPadding: 14
    readonly property int nextSide: 16
    readonly property int action: 72
    readonly property int actionPadding: 12
    readonly property int actionIcon: 18
    readonly property int markTall: 16 // ours: an important event, taller than the 12 px ticks
    readonly property int markLine: 2
    readonly property int markLineGap: 3 // ours: a focus block runs under the ticks

    // Now playing, and the design audit: on its cover
    readonly property real shadeTop: 0.78 // the tabs are there
    readonly property real shadeTabs: 0.15 // ours: as dark until under them, for 4.5:1 on a white cover
    readonly property real shadeHigh: 0.34 // of the height
    readonly property real shadeHighOpacity: 0.32
    readonly property real shadeLow: 0.6
    readonly property real shadeLowOpacity: 0.62
    readonly property real shadeBottom: 0.92
    readonly property int transportIcon: 18
    readonly property int transportDot: 4
    readonly property int play: 44
    readonly property real playGround: 0.16 // of its own ink
    readonly property int alongGap: 16
    readonly property int coverGap: 24
    readonly property int transport: 36
    readonly property int bars: 96
    readonly property int barWidth: 20
    readonly property int smallCover: 32
    readonly property int smallCoverRadius: 8
    readonly property int artistRow: 48
    readonly property int half: 284 // each half of the week, with a 24 px gap
    readonly property int lyricRow: 32
    readonly property int count: 5000 // how often listening is added up

    // Calendar; the rows are ours
    readonly property int days: 7
    readonly property int dayRow: 43
    readonly property int dayLabel: 72

    // Satellites, board 01; the inside of a grown one is ours
    readonly property int gap: 10
    readonly property int gapHanging: 20
    readonly property int tuck: 30 // ours: how far under the island they start
    readonly property int satelliteCover: 20
    readonly property int satelliteCoverRadius: 5
    readonly property int coverSide: 8 // from the edge to the cover
    readonly property int barsSide: 14 // and from the bars to the other edge
    readonly property int satelliteGap: 8
    readonly property int satelliteTitle: 140
    readonly property int satelliteButton: 24
    readonly property real paused: 0.5 // ours
    readonly property int pausedFor: 600000
    readonly property int levelEvery: 100 // ours: the bars follow the sound ten times a second
    readonly property int recordingWidth: 200
    readonly property int timer: 12
    readonly property int besideNote: 280 // ours: a notification beside it, at most
    readonly property int besidePoint: 5
    readonly property int besideLevel: 200 // ours
    readonly property int privacyRing: 10 // ours: hollow, while Pole hides what is yours
    readonly property int recordingHold: 3000
    readonly property int castSettle: 1000 // ours: how long a stream may outlive our recording

    // Small news, board 02, tiles 08 and 09
    readonly property int newsWidth: 220
    readonly property int breakWidth: 240
    readonly property int finishedHold: 2000
    readonly property int soonHold: 5000 // for the rain; the same for a reminder
    readonly property int finishedHeight: 12
    readonly property int chargingHold: 3000
    readonly property int batteryCritical: 5
    readonly property real diskLow: 1e9 // ours: less than 1 GB free
    readonly property int diskEvery: 60000 // ours

    // Break reminder
    readonly property int breakIdle: 300000
    readonly property int breakHold: 10000
    readonly property int snooze: 1200000
    readonly property int breakCount: 60000 // ours: how often use is added up

    // Game mode
    readonly property int gameWidth: 260
    readonly property int gameHeight: 22
    readonly property int cpuEvery: 2000 // ours

    // Startup; the strokes are ours
    readonly property int startWidth: 120
    readonly property int startLimit: 5000
    readonly property int stroke: 90
    readonly property int strokeWidth: 3
    readonly property int strokeHeight: 12
    readonly property int strokeGap: 9

    // Top of the screen
    readonly property int windowGap: 2 // from the island at rest to a window, seen on screen
    readonly property int hideFor: 200
    // turned on or off in the settings: it grows from the edge, and goes back into it
    readonly property int bornWidth: 60
    readonly property int besideAfter: 200 // what is beside it comes out once it is there
    readonly property int markWidth: 26
    readonly property int markHeight: 3
    readonly property int callFor: 300 // a rest on the top edge
    readonly property int callOut: 1000 // and away from it
    readonly property int peekFor: 2000
}
