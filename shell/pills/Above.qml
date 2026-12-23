import QtQuick
import Quickshell
import Quickshell.Wayland
import qs
import qs.kit
import qs.services
import qs.pills

// The window over the desktop for what the paddock opens: the background apps
// panel, or an app's menu. It takes the keyboard, and a click outside closes it.
Scope {
    id: root

    readonly property bool panel: Shared.open === "background apps"
    readonly property bool menu: Over.open
    property bool leaving: false // the panel is still sliding out

    // a window just took this whole screen, by a key of niri. Opening the panel over
    // one is fine
    readonly property string output: menu ? Over.output : Shared.output
    readonly property bool fullscreen: Fullscreen.on(output)

    onPanelChanged: if (panel) leaving = true
    onFullscreenChanged: if (fullscreen) close()

    function close(): void {
        Shared.hide("background apps");
        Over.close();
    }

    LazyLoader {
        active: root.panel || root.menu || root.leaving

        PanelWindow {
            id: window

            readonly property string output: root.output
            readonly property real k: Math.min(screen.width, screen.height) / Spec.design
            readonly property bool shelf: Options.bottom !== "off"
            readonly property real hang: !shelf ? Spec.panelGap : Shared.hanging[output] ? 0 : Spec.edge

            screen: Quickshell.screens.find(s => s.name === output) ?? Quickshell.screens[0]
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            color: "transparent"
            WlrLayershell.namespace: "pole-pills-above"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: root.panel || root.menu ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
            mask: Region {
                item: root.panel || root.menu ? page : null

                Region { // the paddock stays in reach of the panel, not of a menu
                    readonly property size corner: root.menu ? Qt.size(0, 0) : Corner.on(Shared.output)
                    intersection: Intersection.Subtract
                    x: page.width - width
                    y: page.height - height
                    width: corner.width
                    height: corner.height
                }
            }

            Item {
                id: page
                anchors.fill: parent

                MouseArea {
                    anchors.fill: parent
                    onReleased: root.close()
                }
                Background {
                    id: apps
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    anchors.rightMargin: window.hang * window.k
                    anchors.bottomMargin: (window.shelf ? window.hang + Spec.paddockHeight + Spec.panelGap : window.hang) * window.k
                    scale: window.k
                    transformOrigin: Item.BottomRight
                    open: root.panel
                    onShownChanged: if (shown === 0 && !root.panel) root.leaving = false
                }

                // where the menu hangs from: the top of the pill, under the app
                Item {
                    x: Over.at - width
                    y: page.height - (window.hang + Spec.paddockHeight) * window.k
                    height: Spec.paddockHeight * window.k

                    TrayMenu {
                        id: menu
                        alignRight: true
                        onClosed: Over.item = null
                    }
                }
                // over the middle of a dock app
                Item {
                    x: Over.at
                    y: page.height - (window.hang + Spec.dockHeight) * window.k
                    height: Spec.dockHeight * window.k

                    DockMenu {
                        id: dock
                        onClosed: Over.app = ""
                    }
                }
                Component.onCompleted: page.show()
                Connections {
                    target: Over
                    function onItemChanged(): void { page.show(); }
                    function onAppChanged(): void { page.show(); }
                }
                function show(): void {
                    Over.item ? menu.ask(Over.item) : menu.close();
                    Over.app ? dock.ask(Over.app, Over.output) : dock.close();
                }
            }
        }
    }
}
