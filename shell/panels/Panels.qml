import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs
import qs.config
import qs.kit
import qs.pills as Pills
import qs.panels

// Quick settings, notifications, calendar and power: one window over the desktop
// for the one that is open. It takes the keyboard, and a click outside closes it.
// The background apps panel is in qs.pills, with the pill it belongs to.
Scope {
    id: root

    readonly property list<string> names: [...Shared.panels, "background apps"]
    readonly property string showing: Shared.panels.includes(Shared.open) ? Shared.open : ""
    property bool leaving: false // one is still sliding out
    readonly property bool fullscreen: Pills.Fullscreen.on(Shared.output)

    onShowingChanged: if (showing !== "") leaving = true
    // a window just took the whole screen, by a key of niri
    onFullscreenChanged: if (fullscreen) close()
    Component.onCompleted: Shared.panels.forEach(name => Shared.offer(name))

    function close(): void {
        if (showing !== "")
            Shared.hide(showing);
    }

    IpcHandler {
        target: "panels"

        function toggle(name: string): string {
            if (!root.names.includes(name))
                return "no panel with that name: " + root.names.join(", ");
            Shared.toggle(name);
            return name;
        }
    }

    LazyLoader {
        active: root.showing !== "" || root.leaving

        PanelWindow {
            id: window
            property bool grows: true // the text, see kit/TextSize.qml

            readonly property real k: Math.min(screen.width, screen.height) / Pills.Spec.design
            readonly property bool hanging: Shared.hanging[Shared.output] ?? false
            readonly property bool shelf: Pills.Options.bottom !== "off"
            readonly property real side: (!shelf ? Pills.Spec.panelGap : Pills.Options.hangs(Shared.output) ? 0 : Pills.Spec.edge) * k
            // above the paddock, and under the island; without them, near the edge
            readonly property real low: !shelf ? side : side + (Pills.Spec.paddockHeight + Pills.Spec.panelGap) * k
            readonly property real high: (!Config.now.island ? Pills.Spec.panelGap
                : (hanging ? 0 : Spec.islandTop) + Spec.islandHeight + Pills.Spec.panelGap) * k
            readonly property real room: (page.height - low - high) / k
            readonly property bool wide: screen.width > Spec.ultrawide
            property bool ready: false // so the first one slides in too

            readonly property real shown: Math.max(quick.shown, notes.shown, month.shown, power.shown)
            onShownChanged: if (shown === 0 && root.showing === "") root.leaving = false

            screen: Quickshell.screens.find(s => s.name === Shared.output) ?? Quickshell.screens[0]
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            color: "transparent"
            WlrLayershell.namespace: "pole-panels"
            // the island goes above it; over a fullscreen window only the overlay shows
            WlrLayershell.layer: root.fullscreen ? WlrLayer.Overlay : WlrLayer.Top
            WlrLayershell.keyboardFocus: root.showing !== "" ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
            mask: Region {
                item: root.showing !== "" ? page : null

                Region {
                    readonly property size corner: Pills.Corner.on(Shared.output)
                    intersection: Intersection.Subtract
                    x: page.width - width
                    y: page.height - height
                    width: corner.width
                    height: corner.height
                }
            }

            Component.onCompleted: ready = true

            Item {
                id: page
                anchors.fill: parent

                MouseArea {
                    anchors.fill: parent
                    onReleased: root.close()
                }
                Quick {
                    id: quick
                    anchors { right: parent.right; bottom: parent.bottom; rightMargin: window.side; bottomMargin: window.low }
                    transformOrigin: Item.BottomRight
                    scale: window.k
                    most: window.room
                    open: window.ready && root.showing === "quick settings"
                }
                Notes {
                    id: notes
                    anchors { right: parent.right; bottom: parent.bottom; rightMargin: window.side; bottomMargin: window.low }
                    transformOrigin: Item.BottomRight
                    scale: window.k
                    most: window.room
                    open: window.ready && root.showing === "notifications"
                }
                Month {
                    id: month
                    // above the clock in the corner; without the shelf, under the island
                    readonly property bool corner: window.shelf || !Config.now.island
                    edge: corner ? Qt.RightEdge : Qt.TopEdge
                    x: corner || window.wide ? parent.width - width - window.side : Math.round((parent.width - width) / 2)
                    y: corner ? parent.height - height - window.low : window.high
                    transformOrigin: corner ? Item.BottomRight : window.wide ? Item.TopRight : Item.Top
                    scale: window.k
                    open: window.ready && root.showing === "calendar"
                }
                PowerMenu {
                    id: power
                    x: Math.round((parent.width - width) / 2)
                    y: window.high
                    transformOrigin: Item.Top
                    scale: window.k
                    open: window.ready && root.showing === "power"
                }
            }
        }
    }
}
