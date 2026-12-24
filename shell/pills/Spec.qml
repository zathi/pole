pragma Singleton

import Quickshell
import qs

// The bottom of the screen, for a 1080 px tall one.
// "board" is Main.dc.html of the first look of Pole on livery; "kit"
// is livery through shell/kit/Spec.qml. From the shells before this one comes only
// the minimap.
Singleton {
    // "Proportional size"
    readonly property int design: 1080

    // "Bottom pills"
    readonly property int edge: 4
    readonly property int tall: 45 // all three, the minimap's own height
    readonly property int reserved: edge + tall
    readonly property int windowGap: 2 // what is seen between a window and the dock
    readonly property int hairline: 1
    readonly property int most: 3 // pinned background apps

    // "Notch": the free corners keep the radius of the pill
    readonly property int ear: 10

    // "Auto-hide"
    readonly property int markWidth: 26
    readonly property int markHeight: 3
    readonly property int rest: 300 // the pointer on the edge before they come back
    readonly property int turnLag: 60 // turned on or off, the middle one against the outer two
    readonly property int changed: 2000 // after a workspace change
    readonly property int top: 35 // what the island reserves
    readonly property int reach: 1 // the row of pixels that feels the pointer while they are away

    // the minimap of the shell before this one, unchanged
    readonly property int mapWidth: 150
    readonly property int mapMarkX: 23
    readonly property int mapMarkWidth: 4
    readonly property int mapX: 40
    readonly property int mapInner: 88
    readonly property int mapGap: 3
    readonly property real mapScale: 44 / 1915 // a full-width window and its gap are 44 px
    readonly property var mapRows: [{ y: 5, h: 4 }, { y: 15, h: 15 }, { y: 36, h: 4 }]
    readonly property int mapBlockMin: 3
    readonly property int mapBlockRadius: 3
    readonly property int mapBlockRadiusSmall: 2
    readonly property int mapTileGap: 2
    readonly property int mapTileGapSmall: 1 // more than three windows in a column
    readonly property int mapFrameRadius: 6
    readonly property int mapFrameLine: 1
    readonly property int mapFade: 12
    readonly property int mapNotch: 120 // the travel of one wheel notch
    readonly property int mapCooldown: 150 // between two workspaces

    // "Dock"; the padding and the hairline are from the board
    readonly property int dockHeight: tall
    readonly property int dockPadding: 12
    readonly property int cell: 36
    readonly property int icon: 24
    readonly property var icons: ({ small: 20, medium: icon, large: 30 }) // ours: the small and the large
    readonly property int iconRoom: cell - icon // around one, in its cell
    readonly property int iconPointed: 6 // this much larger under the pointer
    readonly property int iconBeside: 2
    readonly property int iconSource: 72 // drawn from twice the largest, so it stays sharp
    readonly property int dockLine: 20
    readonly property int lineGap: 4
    readonly property int tick: 2
    readonly property int tickFocused: 4
    readonly property int tickHeight: 4
    readonly property int tickRadius: 1
    readonly property int tickBelow: 2 // under the cell
    readonly property int nameDelay: 600
    readonly property int nameText: 10

    readonly property int menuWidest: 320 // ours: a window title longer than this is cut
    // live previews: ours, until there is a board
    readonly property int previewLinger: 300 // to cross from the dock to the previews
    readonly property int previewHeight: 120
    readonly property int previewWidest: 214
    readonly property int previewNarrowest: 90

    // "Paddock"; the measures are from the board
    readonly property int paddockHeight: tall
    // the design audit, 2026-12-23: three groups, with a line between each two
    readonly property int paddockPadding: 18
    readonly property int paddockEnd: 20 // the padding on the right, after the time
    readonly property int paddockGap: 12 // inside a group
    readonly property int paddockLineGap: 14 // on each side of a line
    readonly property int paddockDate: 8 // between the time and the date
    readonly property int paddockClear: 12 // ours: nearer than this to the dock, the date hides
    readonly property int well: 22 // the number of apps
    readonly property int wellPadding: 6
    readonly property int valueText: 13 // ours, until livery has a type for a value
    readonly property int paddockIcon: 16
    readonly property int bellPoint: 6 // ours: something waits in the notifications
    readonly property int paddockTickBelow: 6
    readonly property int paddockLine: 16
    readonly property int offlineAfter: 1000 // ours: the network takes a moment to answer at start

    // "Background apps panel"
    readonly property int panelWidth: 384 // as the panels beside it
    readonly property int panelGap: 14
    readonly property int key: 52
    readonly property int columns: 5
    readonly property int rows: 4 // ours: before it scrolls
    readonly property int keyPoint: 8 // ours: from the bottom of the key
    readonly property int keyLip: 1
}
