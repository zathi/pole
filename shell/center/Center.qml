import QtQuick
import Quickshell
import Quickshell.Wayland
import qs
import qs.kit
import qs.center

// The panel that Mod opens, in the middle of the screen, over a darker desktop. A click
// outside closes it, and Esc first goes back from an open list. While a letter is on its
// way to the launcher the window stays, clear, and keeps the keyboard: mod/TypeAhead.qml.
Scope {
    id: root

    required property string name // in Shared
    readonly property bool open: Shared.open === name
    readonly property bool held: open || Shared.handing

    onOpenChanged: open ? folding.stop() : folding.start()

    Timer { // closed, and still on its way out
        id: folding
        interval: Motion.delay
    }

    LazyLoader {
        active: root.held || folding.running

        PanelWindow {
            id: window

            property int frames: 0 // since it opened
            // Its turn with the keyboard: what was typed on the way here goes to Catcher,
            // and niri would give it to the newer of the two.
            property bool mine: false
            readonly property real side: screen ? Math.min(screen.width, screen.height) / Spec.design : 1
            readonly property real k: Math.min(side, (page.width - 2 * Spec.edge * side) / board.width,
                (page.height - 2 * Spec.edge * side) / board.height)

            screen: Quickshell.screens.find(s => s.name === Shared.output) ?? Quickshell.screens[0]
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            color: "transparent"
            WlrLayershell.namespace: "pole-mod"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: root.held && mine ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
            mask: Region { item: root.open ? page : null }

            Connections {
                target: Shared
                function onDrawnChanged(): void { // written back by Catcher as it lets go
                    if (!Shared.drawn && root.open)
                        window.mine = true;
                }
            }
            Shortcut { // before the field has it, which closes the panel
                sequence: "Escape"
                enabled: root.open && board.listed
                onActivated: board.back()
            }
            Connections { // the keyboard may come here once the panel is on the screen
                target: root.open && !Shared.drawn ? page.Window.window : null
                function onFrameSwapped(): void {
                    if (++window.frames > 1)
                        Shared.drawn = true;
                    else
                        target.update(); // without motion there may be no second one
                }
            }

            Item {
                id: page
                anchors.fill: parent
                opacity: 0
                states: State {
                    when: root.open && board.ready
                    PropertyChanges { page.opacity: 1 }
                }
                transitions: Transition {
                    NumberAnimation { property: "opacity"; duration: root.open ? Motion.fade : Motion.delay }
                }

                Rectangle {
                    anchors.fill: parent
                    color: Dark.bgPanel
                    opacity: Livery.theme === "light" ? Spec.scrimLight : Spec.scrim
                }
                MouseArea {
                    anchors.fill: parent
                    // on release, as the launcher: see launcher/Floating.qml
                    onReleased: Shared.hide(root.name)
                }
                MouseArea { // between two tiles is not outside
                    anchors.fill: board
                    scale: board.scale
                }
                Board {
                    id: board
                    property bool ready: false

                    anchors.centerIn: parent
                    scale: window.k
                    focus: true
                    page: root.open ? Shared.page : kept
                    property string kept // the list stays while the panel goes
                    onPageChanged: if (root.open) kept = board.page
                    onDone: Shared.hide(root.name)
                    onTyped: letter => {
                        search.field.forceActiveFocus();
                        search.field.insert(search.field.length, letter);
                    }
                    Component.onCompleted: ready = true
                    Keys.onEscapePressed: Shared.hide(root.name)

                    Search {
                        id: search
                        name: root.name
                        anchors.fill: parent

                        Connections {
                            target: root
                            function onOpenChanged(): void {
                                if (root.open) {
                                    window.frames = 0;
                                    window.mine = false;
                                    search.field.start();
                                    search.field.forceActiveFocus();
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
