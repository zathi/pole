import QtQuick
import Quickshell
import Quickshell.Wayland
import qs
import qs.kit
import qs.services
import qs.pills

// The bottom of one screen: the minimap, the dock and the paddock, the space they
// keep, and when they step aside. It sits on the top layer, so niri draws a
// fullscreen window over it.
PanelWindow {
    id: root

    required property var modelData
    property bool switched: false // the screen was there before it: someone turned the shelf on

    readonly property string output: modelData.name
    readonly property real k: Math.min(modelData.width, modelData.height) / Spec.design
    readonly property bool hanging: Shared.hanging[output] ?? false
    readonly property bool hides: Options.bottom === "auto"

    // after the start, and never while this screen is being shared
    readonly property bool allowed: Shared.started && Options.bottom !== "off" && !Options.off.includes(output) && !Sharing.shows(output)
    readonly property bool wanted: !hides || !covered || called || moved || Niri.overview
        || (["background apps", "quick settings", "notifications", "calendar"].includes(Shared.open) && Shared.output === output)
        || (Shared.open === "launcher" && Shared.output === output)
        || (Over.open && Over.output === output)
        || (Previews.open && Previews.output === output)
    readonly property bool up: allowed && wanted && drawn
    property bool drawn: false // the first frame of a window takes a few to come: the pills move after it
    onDrawnChanged: if (turning) turned.restart()

    // there is a dock here, also while it is hidden: what opens over it asks this
    readonly property bool there: allowed && !Fullscreen.on(output)

    onThereChanged: tell(there)
    Component.onCompleted: {
        tell(there);
        turning = switched && Shared.started && !Motion.reduced;
    }
    Component.onDestruction: tell(false)

    function tell(there: bool): void {
        Shared.docks = Object.assign({}, Shared.docks, { [output]: there });
    }

    // turned on or off in the settings, and not only hidden
    readonly property bool kept: Options.bottom !== "off" && !Options.off.includes(output)
    property bool turning: false
    onKeptChanged: {
        if (!Shared.started || Motion.reduced)
            return;
        turning = true;
        turned.restart();
    }
    Timer {
        id: turned
        interval: Motion.delay + Motion.morph
        onTriggered: root.turning = false
    }

    property bool called: false // by the pointer
    property bool moved: false // to another workspace, a moment ago

    readonly property var workspace: Niri.on(output).find(w => w.is_active) ?? null
    // the columns of windows on the screen, not scrolled out of it
    readonly property var inView: {
        const view = Niri.views[workspace?.id]?.x ?? 0;
        return !workspace ? [] : Niri.columns(workspace.id).filter(c => c.x + c.width > view && c.x < view + modelData.width);
    }
    // a window reaches down to where the pills are
    readonly property bool covered: {
        if (!workspace)
            return false;
        const limit = modelData.height - Spec.reserved * k;
        const tall = c => c.tiles.reduce((sum, t) => sum + t.layout.tile_size[1] + Niri.gap, Niri.gap + Spec.top * k);
        return inView.some(c => tall(c) > limit)
            || Niri.floating(workspace.id).some(w =>
                w.layout.tile_pos_in_workspace_view[1] + w.layout.tile_size[1] > limit);
    }

    // none around a window maximized to the edges, the only one as wide as the screen
    // that is not fullscreen
    readonly property real gap: !Niri.available || inView.some(c => c.width >= modelData.width
        && c.tiles[0].layout.tile_size[1] < modelData.height) ? 0 : Niri.gap
    // the dock hangs whenever windows are beside it, so that is the one they keep clear
    // of, also before it does: none moves when it changes shape. With the island set to
    // always float (Shared.floats, for Phase 8) it is the floating one
    readonly property real tallest: Shared.floats ? Spec.edge + Spec.dockHeight : Spec.dockHeight

    screen: modelData
    color: "transparent"
    anchors {
        bottom: true
        left: true
        right: true
    }
    implicitHeight: Math.ceil(2 * Spec.reserved * k) // the pills, and an app's name above them
    // up to the top of the dock, and the space to a window. niri adds its own gap to
    // what is reserved, so that is taken off
    exclusiveZone: Options.bottom !== "reserve" || Options.off.includes(output) ? 0
        : Math.max(0, Math.ceil(tallest * k + Spec.windowGap - gap))

    WlrLayershell.namespace: "pole-pills"
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    // only the pills feel the pointer; while they are away, the edge does
    mask: Region {
        Felt { pill: map; k: root.k }
        Felt { pill: dock; k: root.k }
        Felt { pill: paddock; k: root.k }
        Region { item: root.hides && root.allowed && !root.up ? edge : null }
    }

    onWorkspaceChanged: {
        const id = workspace?.id ?? -1;
        if (still.last !== -1 && id !== still.last) {
            moved = true;
            still.restart();
        }
        still.last = id;
    }
    Timer {
        id: still
        property int last: -1
        interval: Spec.changed
        onTriggered: root.moved = false
    }

    Item {
        id: page
        width: root.width / root.k
        height: root.height / root.k
        scale: root.k
        transformOrigin: Item.TopLeft

        Connections {
            target: root.drawn ? null : page.Window.window
            function onFrameSwapped(): void { root.drawn = true; }
        }
        HoverHandler {
            id: pointer
            onHoveredChanged: {
                if (!hovered) {
                    rest.stop();
                    leave.restart();
                    return;
                }
                leave.stop();
                if (root.up)
                    root.called = true;
                else
                    rest.restart();
            }
        }
        Timer {
            id: rest
            interval: Spec.rest
            onTriggered: root.called = true
        }
        Timer {
            id: leave
            interval: Options.linger
            onTriggered: root.called = false
        }

        Item {
            id: edge
            y: parent.height - height
            width: parent.width
            height: Spec.reach
        }
        Repeater {
            model: [map, dock, paddock]

            Rectangle {
                required property Base modelData

                x: modelData.x + (modelData.width - width) / 2
                y: parent.height - height
                width: Spec.markWidth
                height: Spec.markHeight
                radius: height / 2
                color: Livery.textTertiary
                opacity: root.hides && root.allowed && !root.up && modelData.used ? 1 : 0

                Behavior on opacity { NumberAnimation { duration: Motion.fade } }
            }
        }

        Minimap {
            id: map
            output: root.output
            screenWidth: root.modelData.width
            screenHeight: root.modelData.height
            hanging: root.hanging
            used: Options.minimap && Niri.available
            up: root.up && used
            turning: root.turning
        }
        Dock {
            id: dock
            output: root.output
            hanging: root.hanging
            up: root.up
            turning: root.turning
        }
        Paddock {
            id: paddock
            output: root.output
            hanging: root.hanging
            up: root.up && used
            turning: root.turning
            room: (page.width - dock.full) / 2 - Spec.paddockClear - beside
            readonly property size taken: up ? Qt.size(touch.width * root.k, touch.height * root.k) : Qt.size(0, 0)
            onTakenChanged: Corner.tell(root.output, taken)
            Component.onDestruction: Corner.tell(root.output, Qt.size(0, 0))
        }
    }
}
