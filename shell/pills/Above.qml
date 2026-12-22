import QtQuick
import Quickshell
import Quickshell.Wayland
import qs
import qs.kit
import qs.pills

// The window over the desktop for what the paddock opens: the background apps
// panel, or an app's menu. It takes the keyboard, and a click outside closes it.
Scope {
    id: root

    readonly property bool panel: Shared.open === "background apps"
    readonly property bool menu: Over.item !== null
    property bool leaving: false // the panel is still sliding out

    onPanelChanged: if (panel) leaving = true

    LazyLoader {
        active: root.panel || root.menu || root.leaving

        PanelWindow {
            id: window

            readonly property string output: root.menu ? Over.output : Shared.output
            readonly property real k: Math.min(screen.width, screen.height) / Spec.design
            readonly property real hang: Shared.hanging[output] ? 0 : Spec.edge

            screen: Quickshell.screens.find(s => s.name === output) ?? Quickshell.screens[0]
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            color: "transparent"
            WlrLayershell.namespace: "pole-pills-above"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: root.panel || root.menu ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
            mask: Region { item: root.panel || root.menu ? page : null }

            Item {
                id: page
                anchors.fill: parent

                MouseArea {
                    anchors.fill: parent
                    onPressed: {
                        Shared.hide("background apps");
                        Over.item = null;
                    }
                }
                Background {
                    id: apps
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    anchors.rightMargin: window.hang * window.k
                    anchors.bottomMargin: (window.hang + Spec.paddockHeight + Spec.panelGap) * window.k
                    scale: window.k
                    transformOrigin: Item.BottomRight
                    open: root.panel
                    onShownChanged: if (shown === 0 && !root.panel) root.leaving = false
                }

                // where the menu hangs from: the top of the pill, under the app
                Item {
                    x: Over.right - width
                    y: page.height - (window.hang + Spec.paddockHeight) * window.k
                    height: Spec.paddockHeight * window.k

                    TrayMenu {
                        id: menu
                        alignRight: true
                        onClosed: Over.item = null
                    }
                }
                Component.onCompleted: if (root.menu) menu.ask(Over.item)
                Connections {
                    target: Over
                    function onItemChanged(): void {
                        if (Over.item)
                            menu.ask(Over.item);
                        else
                            menu.close();
                    }
                }
            }
        }
    }
}
