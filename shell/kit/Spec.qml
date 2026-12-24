pragma Singleton

import QtQuick
import Quickshell
import qs

// Measures livery draws on its boards but does not publish as tokens, in px and
// ms. Every line cites its board. When one becomes a token, delete it here.
Singleton {
    // 08 Vocabulary, Point
    readonly property int point: 6

    // the 1 px line around a surface, all boards
    readonly property int line: 1

    // 08, Sectors
    readonly property int sectorsWidth: 120
    readonly property int sectorHeight: 4
    // board 11, "Tear-off": a film over what is cleared, and the corner that shows it
    readonly property real filmEdge: 0.16
    readonly property real filmMiddle: 0.04
    readonly property real filmTurn: 14
    readonly property real filmX: 0.7 // of its width
    readonly property real filmY: 0.9 // of its height
    readonly property int filmCorner: 22
    readonly property real filmCornerOpacity: 0.26
    readonly property int sectorGap: 3
    readonly property int sectorRadius: 2

    // 08, Ruler
    readonly property int tickWidth: 2
    readonly property int tickGap: 3
    readonly property int tickMinor: 8
    readonly property int tickMajor: 12
    readonly property int tickRadius: 1

    // 08, Ring
    readonly property int ring: 22
    readonly property int ringLine: 2
    readonly property int ringFlagLine: 3 // banded: the flag outside, chalk inside
    readonly property int ringEmpty: 10
    readonly property int ringEmptyLine: 1

    // 08, Rim
    readonly property real rimOpacity: 0.45
    readonly property int rimGlow: 18
    readonly property real rimGlowOpacity: 0.18
    readonly property int rimFade: 120 // 05 Motion, 02 a flag arrives

    // 08, Chequer
    readonly property int chequer: 48
    readonly property int chequerSquare: 5
    readonly property int chequerRadius: 6
    readonly property int chequerHold: 2000 // 05 Motion, 08 finished

    // 08, Bracket
    readonly property int bracketWidth: 12
    readonly property real bracketLine: 1.5
    readonly property int bracketRadius: 6
    readonly property int bracketInset: 2

    // 08, Kerb; the longest one is from 11 References, slider limits
    readonly property int kerbHeight: 4
    readonly property int kerbStripe: 3
    readonly property int kerbMax: 14
    // hard to pull, then let go all at once, never bounced
    readonly property int kerbPull: 56 // the pull that gives half of it
    readonly property int kerbStep: 14 // the pull of one key press or wheel notch
    readonly property int kerbSnap: 100

    // 08, Pill
    readonly property int pillPadding: 9
    readonly property int pillPaddingCount: 7
    readonly property int pillWeight: 500
    readonly property real pillTracking: 0.02

    // 08, Panel; the travel is from 05 Motion, 06 panels
    readonly property int panelTravel: 24

    // 08, Well
    readonly property int wellPadding: 10

    // 08, Heartbeat; the beat is from 05 Motion, 04 heartbeat
    readonly property int heart: 8
    readonly property int heartHalo: 4
    readonly property real heartHaloOpacity: 0.18
    readonly property int beatRise: 120
    readonly property int beatFall: 140
    readonly property int beatRest: 500
    readonly property real beatLub: 1.35
    readonly property real beatDub: 1.2
    readonly property real beatDim: 0.85

    // 07 Icons
    readonly property int icon: 16
    readonly property int iconSmall: 12
    readonly property int glyphGrid: 20
    readonly property real glyphLine: 1.5
    readonly property real glyphLineSmall: 1.25 // at 16 px and below

    // 09 Components, 09d States
    readonly property int focusGap: 2
    readonly property int focusLine: 2
    readonly property int loadingWidth: 24
    readonly property int loadingHeight: 3
    readonly property int loadingGap: 2
    readonly property real loadingValue: 2 / 3 // drawn still when the progress is unknown
    readonly property int partWeight: 500
    readonly property int chequerStripWidth: 20
    readonly property int chequerStripHeight: 8
    readonly property int chequerStripSquare: 4

    // 09, Button; the hold is from 11 References, hold to confirm
    readonly property int buttonPaddingS: 10
    readonly property int buttonPadding: 14
    readonly property int buttonPaddingL: 20
    readonly property int buttonTextL: 14
    readonly property int buttonIconPopover: 14 // 09b
    readonly property real armedOpacity: 0.14
    readonly property real holdOpacity: 0.28
    readonly property int holdEdge: 2

    // 09, Toggle
    readonly property int toggleWidth: 40
    readonly property int toggleInset: 3
    readonly property int toggleKeyWidth: 18
    readonly property int toggleKeyHeight: 16
    readonly property int toggleKeyRadius: 4
    readonly property int toggleLip: 2
    readonly property int toggleLipDown: 1

    // 09, Segmented
    readonly property int segmentPadding: 3
    readonly property int segmentGap: 2

    // 09, Checkbox and radio
    readonly property int box: 18
    readonly property int boxSmall: 16 // 09b, in a table or a popover
    readonly property int boxRadius: 5
    readonly property int boxTick: 12
    readonly property real boxTickLine: 1.8
    readonly property int boxGap: 10
    readonly property int boxSomeWidth: 8
    readonly property int boxSomeHeight: 2
    readonly property real radioLine: 1.5

    // 09, Field; 09e Forms
    readonly property int fieldPadding: 12
    readonly property int fieldGap: 10
    readonly property int fieldLabelGap: 6
    readonly property int fieldPoint: 5
    readonly property int caretWidth: 2
    readonly property int caretHeight: 14
    readonly property int monoField: 13
    readonly property int textareaMin: 96 // 09b
    readonly property int textareaMax: 240
    readonly property int textareaPadding: 10

    // 09, Menu
    readonly property int menuRadius: Livery.radiusControlL
    readonly property int menuPadding: 6
    readonly property int menuGap: 2
    readonly property int menuItemPadding: 10
    readonly property int menuSeparator: 4 // above and below
    readonly property int menuWidth: 180
    readonly property int menuVisible: 8 // rows before it scrolls, from 09f
    readonly property int anchorGap: 8 // 09b, Popover

    // 09, Slider
    readonly property int sliderTrack: 6
    readonly property int sliderTrackRadius: 3
    readonly property int sliderHandleWidth: 4
    readonly property int sliderHandleHeight: 16
    readonly property int sliderHandlePressed: 14 // 09d
    readonly property int sliderHandleRing: 3
    readonly property int sliderKnob: 14 // the round one, Pole canvas "The Mod panel"
    readonly property int sliderValueWidth: 34
    readonly property int sliderWidth: 240

    // 09, Row and group
    readonly property int groupRadius: Livery.radiusCard
    readonly property int rowPaddingX: 16
    readonly property int rowPaddingY: 13
    readonly property int rowTextGap: 2
    readonly property int rowInset: 4 // the hover surface inside a group

    // 09, Chip
    readonly property int deltaPaddingX: 6
    readonly property int deltaPaddingY: 2
    readonly property int tagPaddingX: 7
    readonly property int tagPaddingY: 3
    readonly property int labelSmall: 10 // mono 10

    // 09, Meter
    readonly property int bar: 4
    readonly property int levelWidth: 2
    readonly property int levelGap: 2
    readonly property int levelHeight: 12
    readonly property int countMax: 3

    // 09, Tabs
    readonly property int tabRadius: Livery.radiusControlL

    // 09, Tooltip
    readonly property int tooltipDelay: 600
    readonly property int tooltipPadding: 10

    // 09, Toast
    readonly property int toastRadius: Livery.radiusCard
    readonly property int toastPaddingX: 16
    readonly property int toastPaddingY: 14
    readonly property int toastPoint: 7
    readonly property int toastWidth: 320
    readonly property int toastHold: 5000

    // 09, Dialog
    readonly property int dialogPadding: 22
    readonly property int dialogGap: 14
    readonly property int dialogTitle: 17
    readonly property int dialogWidth: 360
    readonly property real scrim: 0.6 // 09b Drawer, 09f

    // the design audit, 2026-12-23: under this width an empty state is smaller
    readonly property int emptyNarrow: 320

    // 09, Keycap
    readonly property int keyPadding: 6
    readonly property int keyLip: 1
    readonly property int keyLabelGap: 6

    // 09b, Data table
    readonly property int tableHead: 32
    readonly property int tableRow: 36
    readonly property int tableCheck: 36
    readonly property int tablePadding: 14
    readonly property int tableNumberGap: 24
    readonly property int tableSortIcon: 10

    // 09b, Date and time
    readonly property int calendarPadding: 10
    readonly property int calendarGap: 2
    readonly property int calendarHead: 20
    readonly property int calendarWidth: 240

    // 09b, File upload
    readonly property int dropHeight: 84
    readonly property int dropIcon: 18
    readonly property int dropDash: 3
    readonly property int fileProgress: 30

    // 09b, Sidebar
    readonly property int sidebarWidth: 240
    readonly property int sidebarGap: 4

    // 09b, Breadcrumbs
    readonly property int crumbGap: 6
    readonly property int crumbMax: 4
    readonly property int crumbRadius: 4

    // 09b, Drawer
    readonly property int drawerWidth: 360
    readonly property int drawerPadding: 18
    readonly property int drawerTitle: 15

    // 09b, Avatar and badge
    readonly property var avatarSizes: [24, 32, 44]
    readonly property var avatarText: [10, 12, 15]
    readonly property int avatarOverlap: 8
    readonly property int presence: 8
    readonly property int cutout: 2 // the ring that cuts a point out of its surface
    readonly property int badge: 16
    readonly property int badgePadding: 5
    readonly property int badgeMax: 9

    // 09e, Forms
    readonly property int summaryHeight: 40
    readonly property int saveBarHeight: 44
    readonly property int saveBarPadding: 6

    // 09f, Command palette
    readonly property int paletteWidth: 560
    readonly property int paletteField: 52
    readonly property int paletteText: 15
    readonly property int paletteRow: 36
    readonly property int paletteLabel: 26
    readonly property int paletteFooter: 40
    readonly property real paletteTop: 0.2 // of the screen
    readonly property int paletteFooterGap: 18

    // scroll ends share the kerb; a wheel notch past the end holds it this long
    readonly property int kerbWheelHold: 120

    // Pole's own times, from the animations. livery has
    // 330, 200 and 120
    readonly property int full: 660 // the theme, the wallpaper
    readonly property int sector: 90 // from one sector of the wallpaper to the next
    readonly property real sectorShift: 140 / 1920 // the image starts this far to the left, of the screen's width
    readonly property real wallpaperBack: 1.045 // its size while the panel is open
    readonly property int ringOut: 550 // the ring that leaves a notification
    readonly property int lead: Livery.durationContentDelay // the edge of a highlight that goes ahead
    readonly property int tail: 60 // the small delays

    // the same animations: tiles that come out of a line, join and part
    readonly property int pieceLine: 130
    readonly property int pieceLineHeight: 2
    readonly property int pieceGap: 12
    readonly property real pieceSeam: 1 // two that touch overlap this much, a whole soft edge, so no seam shows
    readonly property real pieceNear: 0.05 // under this split they are one
    readonly property int pieceSlots: 12
    readonly property int pieceSlip: 150 // before the keys slip out from under the list

    // The design audit: the light of a tile, by shares of its
    // width and height, and the shadow under it
    readonly property vector4d tileLight: Qt.vector4d(0.85, 0, 1.2, 1.3) // its centre and reach
    readonly property real tileLightTurn: 0.45
    readonly property real tileEdge: 0.1
    readonly property int tileEdgeReach: 8 // a piece this far down the whole has no light on its edge
    readonly property var tileElevation: [
        { x: 0, y: 0, blur: 0, spread: line, color: Livery.lineHairline },
        Livery.theme === "light" ? lightShadow : { x: 0, y: 16, blur: 40, spread: 0, color: Qt.alpha(Dark.bgFloat, 0.35) }
    ]
    readonly property var lightShadow: ({ x: 0, y: 6, blur: 18, spread: 0, color: Qt.alpha(Dark.bgFloat, 0.14) })
    // livery's is made for dark. Look tells a surface that stays dark in every theme
    function floating(look: var): var {
        return look === Livery && Livery.theme === "light" ? tileElevation : Livery.elevationFloating;
    }
    // a dialog, over what floats: the same, a little stronger
    function overlay(look: var): var {
        return look === Livery && Livery.theme === "light"
            ? [tileElevation[0], { x: 0, y: 12, blur: 36, spread: 0, color: Qt.alpha(Dark.bgFloat, 0.22) }] : Livery.elevationOverlay;
    }
    // the themes in which a tile has light on it
    readonly property bool lit: Livery.theme !== "light" && Livery.theme !== "high-contrast"
    readonly property int well: 44 // under an icon
    readonly property int wellIcon: 18

    // the same animations: a card that opens from the screen's edge
    readonly property int edge: 3
    readonly property real edgeLit: 0.02 // it is a light until it opens
    readonly property int edgeWait: 80 // what is on it leaves first
    readonly property real ringOutOpacity: 0.7
    readonly property int ringOutAcross: 6
    readonly property real ringOutAlong: 0.3
}
