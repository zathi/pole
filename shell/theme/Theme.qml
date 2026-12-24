import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland
import qs
import qs.config
import qs.island as Island
import qs.kit
import qs.kit as Kit
import qs.pills as Pills
import qs.services
import qs.theme

// Which theme Pole wears. One you choose opens as a circle from where you chose it
// (Shared.themeFrom), or from the bottom of the screen: each screen is photographed, the
// photograph covers it, the theme changes under it, and a hole grows in it. Input is the
// windows' all along. One that comes by itself, by the hour or with a profile, is just there.
//
// The photograph is of your screen: it is only ever in XDG_RUNTIME_DIR, readable by you,
// and is gone as soon as it is read, and on every way out.
Scope {
    id: root

    readonly property string want: Config.now.theme
    readonly property string folder: Quickshell.env("XDG_RUNTIME_DIR") + "/pole/theme"

    property bool alone: true // it changes by itself: also while Pole starts
    property int turn: 0 // the photographs of each have their own name
    property bool turning: false
    property bool taken: false
    property bool open: false // the theme changed, and the hole grows
    property var spot: null // { output, x, y }

    readonly property bool playing: Island.Options.game(Niri.focusedWindow?.app_id ?? "")
        && Pills.Fullscreen.on(Niri.focusedWorkspace?.output ?? "")

    // the hour and the profiles say so before the theme does, in the same turn
    function byItself(): void {
        alone = true;
        Qt.callLater(() => root.alone = !Config.looked);
    }
    Connections {
        target: Config
        function onDayChanged(): void { root.byItself(); }
        function onProfileChanged(): void { root.byItself(); }
        function onLookedChanged(): void { root.byItself(); }
    }

    onWantChanged: change()
    Component.onCompleted: {
        Livery.theme = want;
        clean(); // what a crash left
        byItself();
    }
    Component.onDestruction: clean()

    function change(): void {
        end();
        const from = Shared.themeFrom;
        Shared.themeFrom = null;
        if (alone || Motion.reduced || Shared.locked || playing) {
            Livery.theme = want;
            return;
        }
        spot = from ? place(from) : null;
        turn++;
        turning = true;
        late.restart();
        grim.running = true;
    }
    // The middle of it on its screen, or null when that cannot be known: niri says where a
    // floating window is, and not where a tiled one is.
    function place(from: Item): var {
        const window = from.QsWindow.window, at = from.mapToItem(null, from.width / 2, from.height / 2);
        if (!window)
            return null;
        // one of the shell's own, which has to have the whole screen
        if (window.exclusionMode !== undefined)
            return window.width === window.screen.width && window.height === window.screen.height ? { output: window.screen.name, x: at.x, y: at.y } : null;
        const layout = Niri.focusedWindow?.layout, tile = layout?.tile_pos_in_workspace_view;
        if (!tile)
            return null;
        const inset = layout.window_offset_in_tile;
        return { output: Niri.focusedWorkspace?.output ?? "", x: tile[0] + inset[0] + at.x, y: tile[1] + inset[1] + at.y };
    }
    // said, and no change came of it
    Connections {
        target: Shared
        function onThemeFromChanged(): void {
            if (Shared.themeFrom)
                Qt.callLater(() => Shared.themeFrom = null);
        }
    }

    // every way out: the theme is on, and nothing covers it
    function end(): void {
        if (!turning)
            return;
        late.stop();
        turning = false;
        taken = false;
        open = false;
        clean();
        Livery.theme = want;
    }
    function clean(): void {
        Quickshell.execDetached(["rm", "-rf", folder]);
    }

    // all of the screens have it, or have waited long enough
    function look(): void {
        if (!turning || !taken || open)
            return;
        const all = screens.instances;
        if (all.some(w => !w.read))
            return;
        if (all.some(w => !w.covered))
            return;
        late.stop();
        clean();
        Livery.theme = want;
        open = true;
    }
    Timer {
        id: late
        interval: Spec.late
        onTriggered: root.end()
    }

    Tied {
        id: grim
        program: ["sh", "-c", `command -v grim > /dev/null || exit 127
            umask 077; mkdir -p "$1" || exit; d=$1; n=$2; shift 2
            for o; do grim -t ppm -o "$o" "$d/$n-$o.ppm" & all="$all $!"; done
            for p in $all; do wait "$p" || exit 1; done`,
            "sh", root.folder, root.turn, ...Quickshell.screens.map(s => s.name)]
        onExited: code => {
            if (!root.turning)
                root.clean(); // it ended meanwhile
            else if (code !== 0)
                root.end();
            else
                root.taken = true;
        }
    }

    Variants {
        id: screens
        // made while the photograph is taken: they are clear, so they are not in it
        model: root.turning ? Quickshell.screens : []

        PanelWindow {
            id: window

            required property ShellScreen modelData
            readonly property point at: root.spot?.output === modelData.name ? Qt.point(root.spot.x, root.spot.y) : Qt.point(width / 2, height)
            // to the corner farthest from there
            readonly property real reach: Math.hypot(Math.max(at.x, width - at.x), Math.max(at.y, height - at.y))
            readonly property bool read: photo.status === Image.Ready
            property bool covered: false
            property real grown: 0

            // Only the hole moves, and it is not itself on show: now and then Qt did not count that
            // as something to draw, and the circle stopped where it was until the end.
            onGrownChanged: all.Window.window?.update()
            onReadChanged: root.look()
            onCoveredChanged: root.look()

            screen: modelData
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            color: "transparent"
            mask: Region {}
            WlrLayershell.namespace: "pole-theme"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

            Item {
                id: all
                anchors.fill: parent

                Image {
                    id: photo
                    anchors.fill: parent
                    source: root.taken ? `file://${root.folder}/${root.turn}-${window.modelData.name}.ppm` : ""
                    asynchronous: true
                    cache: false
                    visible: !root.open
                    onStatusChanged: if (status === Image.Error) root.end()
                }
                Item {
                    id: hole
                    anchors.fill: parent
                    visible: false
                    layer.enabled: root.open

                    Rectangle {
                        readonly property real reach: window.reach * window.grown

                        x: window.at.x - reach
                        y: window.at.y - reach
                        width: 2 * reach
                        height: width
                        radius: reach
                    }
                }
                MultiEffect {
                    anchors.fill: parent
                    source: photo
                    visible: root.open
                    maskEnabled: root.open
                    maskSource: hole
                    maskInverted: true
                    // the circle's own soft edge, from 0 to 1
                    maskThresholdMin: 0.5
                    maskSpreadAtMin: 1
                }
                // the frame after the one it was drawn for is on the screen
                Connections {
                    target: all.Window.window
                    enabled: window.read && !window.covered
                    property int frames: 0
                    function onFrameSwapped(): void {
                        if (++frames >= 2)
                            window.covered = true;
                        else
                            all.Window.window.update();
                    }
                }
            }

            Morph {
                id: growing
                target: window
                property: "grown"
                to: 1
                duration: Motion.ms(Kit.Spec.full)
                onFinished: root.end()
            }
            Connections {
                target: root
                function onOpenChanged(): void { if (root.open) growing.start(); }
            }
        }
    }
}
