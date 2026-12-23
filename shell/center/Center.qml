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
    property bool built: false // from when the keys are heard: see Shared.heard
    readonly property bool heard: open && Shared.heard

    onHeardChanged: if (heard) built = true
    onHeldChanged: if (!held && !folding.running) built = false

    onOpenChanged: open ? folding.stop() : folding.start()

    Timer { // closed, and still on its way out
        id: folding
        interval: Motion.delay
        onTriggered: if (!root.held) root.built = false
    }

    LazyLoader {
        active: root.built

        PanelWindow {
            id: window

            // Its turn with the keyboard, from the first Tab or list. Until then Catcher has
            // it: a letter typed while the keyboard moves would be lost. Not on a press: a
            // click is lost now and then when the keyboard moves in the middle of it.
            property bool mine: false
            // what is typed in a list is for the panel: a network's password must never
            // reach the launcher
            readonly property bool listed: root.open && board.listed
            onListedChanged: if (listed && !mine) Shared.reached(0)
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
                function onReached(way: int): void {
                    if (!root.open || window.mine)
                        return;
                    window.mine = true;
                    if (way !== 0) {
                        Modality.keys = true; // the ring shows from the first Tab
                        search.field.nextItemInFocusChain(way > 0).forceActiveFocus();
                    }
                }
            }
            Shortcut { // before the field has it, which closes the panel
                sequence: "Escape"
                enabled: root.open && board.listed
                onActivated: board.back()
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
                        served: root.open && !window.mine
                        anchors.fill: parent

                        Connections {
                            target: root
                            function onOpenChanged(): void {
                                if (root.open) {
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
