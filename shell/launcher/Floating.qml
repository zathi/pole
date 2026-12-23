import QtQuick
import Quickshell
import Quickshell.Wayland
import qs
import qs.kit
import qs.launcher

// The launcher and the clipboard in a shape of their own, when they do not grow
// from the island. "dock": over the dock, rising from there, and the field stays put
// while the results grow upwards. "centre": in the middle of the screen, where it
// opens from a line both ways; then its top stays put and the results grow downwards.
Scope {
    id: root

    required property string name // in Shared
    property string at // "dock", "centre", or "" for closed
    property Component content
    readonly property bool open: at !== ""
    property bool centred: false // and it stays so while it folds

    onAtChanged: if (at !== "") centred = at === "centre"
    onOpenChanged: open ? folding.stop() : folding.start()

    // closed, and still on its way out
    Timer {
        id: folding
        interval: Motion.morph + Spec.shotClear
    }

    LazyLoader {
        active: root.open || folding.running

        PanelWindow {
            id: window
            property bool grows: true // the text, see kit/TextSize.qml

            readonly property real k: screen ? Math.min(screen.width, screen.height) / Spec.design : 1

            screen: Quickshell.screens.find(s => s.name === Shared.output) ?? Quickshell.screens[0]
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            color: "transparent"
            WlrLayershell.namespace: "pole-launcher"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: root.open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
            mask: Region { item: root.open ? page : null }

            Item {
                id: page
                anchors.fill: parent

                Rectangle {
                    anchors.fill: parent
                    color: Dark.bgFloat
                    opacity: root.open && body.ready ? Spec.dims : 0
                    Behavior on opacity { NumberAnimation { duration: Motion.fade } }
                }
                MouseArea {
                    anchors.fill: parent
                    // on release: closed on the press, niri loses the next clicks on the dock
                    // until the pointer moves
                    onReleased: Shared.hide(root.name)
                }
                Rectangle {
                    id: body

                    property bool ready: false
                    property real out: 0 // 0 is closed, 1 open
                    property real tall: inside.implicitHeight
                    readonly property real room: page.height / window.k
                    property real head // of the centred one: in the middle with what it opened with

                    // from the screen's bottom, what is under it
                    readonly property real under: (Shared.hanging[window.screen?.name] ? 0 : Spec.dockEdge) + Spec.dockHeight + Spec.dockGap
                    readonly property real rest: Math.max(Spec.centreEdge, Math.min(head, room - tall - Spec.centreEdge))

                    // the window has no height yet when this is made
                    readonly property bool measured: room > 0 && inside.implicitHeight > 0
                    onMeasuredChanged: {
                        if (!measured || ready)
                            return;
                        head = Math.round((room - tall) / 2);
                        ready = true;
                        out = Qt.binding(() => root.open ? 1 : 0);
                    }
                    Behavior on out { Morph {} }
                    Behavior on tall {
                        enabled: body.ready
                        Morph {}
                    }

                    anchors.horizontalCenter: parent.horizontalCenter
                    y: (root.centred ? rest + tall * (1 - out) / 2 : room - under - height) * window.k
                    width: root.centred ? Spec.centreFrom + (Spec.width - Spec.centreFrom) * out : Spec.width
                    height: tall * out
                    radius: Math.min(Spec.radius, height / 2)
                    scale: window.k
                    transformOrigin: Item.Top
                    color: Livery.bgFloat
                    clip: true
                    visible: height > 0

                    MouseArea { anchors.fill: parent } // clicks on it stay on it
                    // the field does not move with the height: over the dock it is at the bottom
                    Loader {
                        id: inside
                        x: (parent.width - width) / 2
                        y: root.centred ? -body.tall * (1 - body.out) / 2 : parent.height - height
                        width: Spec.width
                        focus: true
                        opacity: root.open && body.ready ? 1 : 0
                        sourceComponent: root.content
                        Keys.onEscapePressed: Shared.hide(root.name)
                        Behavior on opacity { NumberAnimation { duration: root.open ? Motion.fade : Motion.delay } }
                    }
                }
            }
        }
    }
}
