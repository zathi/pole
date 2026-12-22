import QtQuick
import Quickshell
import Quickshell.Wayland
import qs
import qs.kit
import qs.kit as Kit
import qs.services
import qs.pills

// The windows of a dock app, live, over the app. A click goes to one. It takes no
// keyboard: it is there only while the pointer is.
LazyLoader {
    id: root

    readonly property var ids: Apps.all[Previews.key]?.windows ?? []

    // the last of them closed
    onIdsChanged: if (Previews.open && ids.length === 0) Qt.callLater(Previews.close)
    active: Previews.open

    PanelWindow {
        id: window

        property bool dark: true
        readonly property real k: Math.min(screen.width, screen.height) / Spec.design
        readonly property real hang: Shared.hanging[Previews.output] ? 0 : Spec.edge

        screen: Quickshell.screens.find(s => s.name === Previews.output) ?? Quickshell.screens[0]
        anchors { left: true; right: true; bottom: true }
        implicitHeight: Math.ceil((board.height + Spec.reserved + 2 * Kit.Spec.anchorGap) * k)
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        WlrLayershell.namespace: "pole-previews"
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
        mask: Region {
            x: Math.floor(board.x * window.k)
            y: Math.floor(board.y * window.k)
            width: Math.ceil(board.width * window.k)
            height: Math.ceil(reach.height * window.k)
        }

        Item {
            id: page
            width: window.width / window.k
            height: window.height / window.k
            scale: window.k
            transformOrigin: Item.TopLeft

            // the previews and the way down to the apps, so they stay however slowly
            // the pointer goes from one to the other
            Item {
                id: reach
                z: 1
                x: board.x
                y: board.y
                width: board.width
                height: board.height + Kit.Spec.anchorGap + (Spec.dockHeight - Spec.cell) / 2

                HoverHandler {
                    onHoveredChanged: Previews.held = hovered
                    Component.onDestruction: Previews.held = false
                }
            }
            Surface {
                id: board

                readonly property real room: page.width - 2 * Kit.Spec.anchorGap
                // smaller, all of them, when the screen is too narrow for so many
                readonly property real natural: root.ids.reduce((sum, id) => sum + window.shape(id), 0)
                readonly property real padding: 2 * Livery.spaceControls + (root.ids.length - 1) * Livery.spaceControls
                readonly property real shrink: Math.min(1, (room - padding) / natural)

                radius: Livery.radiusCard
                width: row.width + 2 * Livery.spaceControls
                height: row.height + 2 * Livery.spaceControls
                x: Math.max(Kit.Spec.anchorGap, Math.min(page.width - width - Kit.Spec.anchorGap, Previews.at / window.k - width / 2))
                y: page.height - window.hang - Spec.dockHeight - Kit.Spec.anchorGap - height

                NumberAnimation on opacity {
                    from: 0
                    to: 1
                    duration: Motion.fade
                }
                Row {
                    id: row
                    anchors.centerIn: parent
                    spacing: Livery.spaceControls

                    Repeater {
                        model: ScriptModel { values: root.ids }

                        Preview {
                            required property int modelData
                            win: modelData
                            icon: Quickshell.iconPath(Apps.all[Previews.key]?.entry?.icon ?? Previews.key, true)
                            pictureWidth: window.shape(modelData) * board.shrink
                            pictureHeight: Spec.previewHeight * board.shrink
                        }
                    }
                }
            }
        }

        // as wide as the window is, within reason
        function shape(id: int): real {
            const [w, h] = Niri.windows[id]?.layout.window_size ?? [16, 9];
            return Math.max(Spec.previewNarrowest, Math.min(Spec.previewWidest, Spec.previewHeight * w / Math.max(1, h)));
        }
    }
}
