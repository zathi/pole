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
    readonly property int reserved: 48
    readonly property int windowGap: 2 // what is seen between a window and the dock
    readonly property int hairline: 1
    readonly property int most: 3 // pinned background apps

    // "Notch": the free corners keep the radius of the pill
    readonly property int ear: 10

    // "Auto-hide"
    readonly property int markWidth: 26
    readonly property int markHeight: 3
    readonly property int rest: 300 // the pointer on the edge before they come back
    readonly property int changed: 2000 // after a workspace change
    readonly property int top: 35 // what the island reserves
    readonly property int reach: 1 // the row of pixels that feels the pointer while they are away

    // the minimap of the shell before this one, unchanged. Its 45 px and a 4 px
    // edge are 1 px more than the reserved 48, so it sits 3 px from the bottom.
    readonly property var mapInk: Livery.palettes.dark // its own colours, in every theme
    readonly property int mapWidth: 150
    readonly property int mapHeight: 45
    readonly property int mapEdge: reserved - mapHeight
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
    readonly property int dockHeight: 44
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
    readonly property int paddockHeight: 40
    readonly property int paddockPadding: 14
    readonly property int paddockGap: 10
    readonly property int paddockIcon: 16
    readonly property int bellPoint: 6 // ours: something waits in the notifications
    readonly property int paddockTickBelow: 6
    readonly property int paddockLine: 16
    readonly property int offlineAfter: 1000 // ours: the network takes a moment to answer at start

    // "Background apps panel"
    readonly property int panelWidth: 380
    readonly property int panelGap: 14
    readonly property int key: 52
    readonly property int columns: 5
    readonly property int rows: 4 // ours: before it scrolls
    readonly property int keyPoint: 8 // ours: from the bottom of the key
    readonly property int keyLip: 1
}
