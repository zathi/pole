import QtQuick
import Quickshell
import Quickshell.Wayland
import qs
import qs.kit
import qs.launcher

// The launcher opened from the dock: over it, in the middle of the same screen. It
// rises from there, and the field stays put while the results grow upwards.
Scope {
    id: root

    property bool open: false
    property Component content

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

            property bool dark: true // black in every theme, and the kit follows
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
                    opacity: body.grown ? Spec.dims : 0
                    Behavior on opacity { NumberAnimation { duration: Motion.fade } }
                }
                MouseArea {
                    anchors.fill: parent
                    // on release: closed on the press, niri loses the next clicks on the dock
                    // until the pointer moves
                    onReleased: Shared.hide("launcher")
                }
                Rectangle {
                    id: body

                    property bool grown: false

                    anchors.horizontalCenter: parent.horizontalCenter
                    y: parent.height - ((Shared.hanging[window.screen?.name] ? 0 : Spec.dockEdge) + Spec.dockHeight + Spec.dockGap + height) * window.k
                    width: Spec.width
                    height: grown ? inside.implicitHeight : 0
                    radius: Math.min(Spec.radius, height / 2)
                    scale: window.k
                    transformOrigin: Item.Top
                    color: Dark.bgFloat
                    clip: true
                    visible: height > 0
                    Component.onCompleted: grown = Qt.binding(() => root.open)
                    Behavior on height { Morph {} }

                    MouseArea { anchors.fill: parent } // clicks on it stay on it
                    // it hangs from the bottom, so the field does not move with the height
                    Loader {
                        id: inside
                        anchors.bottom: parent.bottom
                        width: parent.width
                        focus: true
                        opacity: body.grown ? 1 : 0
                        sourceComponent: root.content
                        Keys.onEscapePressed: Shared.hide("launcher")
                        Behavior on opacity { NumberAnimation { duration: body.grown ? Motion.fade : Motion.delay } }
                    }
                }
            }
        }
    }
}
