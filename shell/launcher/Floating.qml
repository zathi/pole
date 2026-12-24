import QtQuick
import Quickshell
import Quickshell.Wayland
import qs
import qs.kit
import qs.center as Center
import qs.launcher
import qs.pills as Pills

// The launcher and the clipboard in a shape of their own, when they do not grow
// from the island. "dock": over the dock, rising from there, and the field stays put
// while the results grow upwards. "centre": in the middle of the screen, where it
// opens from a line both ways; then its top stays put and the results grow downwards.
// In tiles there is no shape: they stand on the darker desktop, where the Mod panel is.
Scope {
    id: root

    required property string name // in Shared
    property string at // "dock", "centre", or "" for closed
    property Component content
    readonly property bool open: at !== ""
    property bool centred: false // and it stays so while it folds
    property real toward: -1 // where it folds after a choice, from its top; -1 is as it opened
    readonly property bool choice: !open && toward >= 0

    onAtChanged: if (at !== "") centred = at === "centre"
    onOpenChanged: {
        if (open) {
            toward = -1;
            folding.stop();
        } else {
            folding.start();
        }
    }

    // closed, and still on its way out
    Timer {
        id: folding
        interval: Motion.morph + (root.choice ? Motion.ms(Spec.foldWait) : 0) + Spec.shotClear
    }

    LazyLoader {
        active: root.open || folding.running

        PanelWindow {
            id: window
            property bool grows: true // the text, see kit/TextSize.qml
            readonly property bool onTile: true // what is in it stands on the light, not on the island's black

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
                    color: Options.tiles ? Dark.bgPanel : Dark.bgFloat
                    opacity: !root.open || !body.ready ? 0 : !Options.tiles ? Spec.dims
                        : Livery.theme === "light" ? Spec.tileDimsLight : Spec.tileDims
                    Behavior on opacity {
                        SequentialAnimation {
                            PauseAnimation { duration: root.choice ? Motion.delay : 0 }
                            NumberAnimation { duration: Motion.fade }
                        }
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    // on release: closed on the press, niri loses the next clicks on the dock
                    // until the pointer moves
                    onReleased: Shared.hide(root.name)
                }
                Item {
                    id: body

                    property bool ready: false
                    property real out: 0 // 0 is closed, 1 open
                    property real tall: inside.implicitHeight
                    readonly property real room: page.height / window.k
                    readonly property bool tiled: Options.tiles
                    readonly property var panel: Center.Spec.layouts[Options.panel] ?? Center.Spec.layouts.mosaic
                    readonly property real wide: tiled ? panel.width : Spec.width
                    property real head // of the centred one: in the middle with what it opened with

                    // from the screen's bottom, what is under it
                    readonly property real under: (Pills.Options.hangs(window.screen?.name ?? "") ? 0 : Spec.dockEdge) + Spec.dockHeight + Spec.dockGap
                    readonly property real rest: Math.max(Spec.centreEdge, Math.min(head, room - tall - Spec.centreEdge))

                    // the window has no height yet when this is made
                    readonly property bool measured: room > 0 && inside.implicitHeight > 0
                    onMeasuredChanged: {
                        if (!measured || ready)
                            return;
                        head = Math.round((room - (tiled ? panel.height : tall)) / 2);
                        ready = true;
                        out = Qt.binding(() => root.open ? 1 : 0);
                    }
                    // where it opens from and folds to, from its top
                    readonly property real middle: root.toward >= 0 ? root.toward : root.centred ? tall / 2 : tall
                    Behavior on out {
                        SequentialAnimation {
                            PauseAnimation { duration: !root.choice ? 0 : body.tiled ? Motion.delay : Motion.ms(Spec.foldWait) }
                            Morph { duration: body.tiled ? Motion.ms(Spec.tileOpening) : Motion.morph }
                        }
                    }
                    Behavior on tall {
                        enabled: body.ready && !body.tiled // the tiles move by themselves
                        Morph {}
                    }

                    anchors.horizontalCenter: parent.horizontalCenter
                    y: tiled ? ((root.centred ? rest : room - under - height) + Spec.tileRise * (1 - out)) * window.k
                        : ((root.centred ? rest : room - under - tall) + middle * (1 - out)) * window.k
                    width: tiled ? wide : root.centred ? Spec.centreFrom + (Spec.width - Spec.centreFrom) * out : Spec.width
                    height: tiled ? tall : tall * out
                    scale: window.k * (tiled ? Spec.tileFrom + (1 - Spec.tileFrom) * out : 1)
                    transformOrigin: Item.Top
                    visible: height > 0

                    TileSurface {
                        anchors.fill: parent
                        radius: Math.min(Spec.radius, height / 2)
                        visible: !body.tiled
                    }
                    MouseArea { anchors.fill: parent } // clicks on it stay on it
                    Item {
                        anchors.fill: parent
                        clip: !body.tiled

                        // the field does not move with the height: over the dock it is at the bottom
                        Loader {
                            id: inside
                            x: (parent.width - width) / 2
                            y: body.tiled ? 0 : root.centred ? -body.middle * (1 - body.out) : body.tall - height - body.middle * (1 - body.out)
                            width: body.wide
                            focus: true
                            opacity: root.open && body.ready ? 1 : 0
                            sourceComponent: root.content
                            Keys.onEscapePressed: Shared.hide(root.name)
                            Behavior on opacity {
                                SequentialAnimation {
                                    // after a choice the content goes piece by piece, by itself
                                    PauseAnimation { duration: root.choice ? Motion.delay : 0 }
                                    NumberAnimation { duration: root.open ? Motion.fade : Motion.delay }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
