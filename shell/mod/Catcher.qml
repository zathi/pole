import QtQuick
import Quickshell
import Quickshell.Wayland
import qs
import qs.mod
import qs.pills as Pills

// The keyboard of the Mod panel until the panel needs it, for Tab or a field, or until the
// launcher is ready for it: a window of one clear pixel on each screen. It is there before the panel, so a letter
// typed right after the tap is not the window's: making a window takes longer than
// that. For the launcher it lets go once that is drawn and nothing was typed for a moment.
Scope {
    id: root

    required property string name
    required property bool on // Mod may open the panel
    property bool holding: false

    function release(): void {
        holding = false;
        Shared.heard = false;
        Shared.handing = false;
        Shared.drawn = false;
    }
    Connections {
        target: Shared
        function onOpenChanged(): void {
            if (Shared.open === root.name && Shared.seated)
                return;
            if (Shared.open === root.name) {
                Shared.handing = false;
                Shared.drawn = false;
                root.holding = true;
                late.restart();
            } else if (!(Shared.open === "launcher" && Shared.handing)) {
                root.release();
            }
        }
        function onReached(): void {
            if (Shared.open === root.name)
                root.release();
        }
        function onStruck(): void {
            if (quiet.running)
                quiet.restart();
        }
    }
    Timer {
        id: quiet
        interval: Spec.quiet
        running: Shared.drawn && Shared.handing
        onTriggered: root.release()
    }
    // the keyboard did not come here: the panel opens anyway
    Timer {
        id: late
        interval: Spec.late
        onTriggered: Shared.heard = root.holding
    }
    // the launcher did not come: the keyboard goes back anyway
    Timer {
        interval: Spec.handing
        running: Shared.handing && !Shared.drawn
        onTriggered: root.release()
    }

    Variants {
        model: Quickshell.screens

        LazyLoader {
            id: loader
            required property var modelData
            readonly property bool takes: root.holding && Shared.output === modelData.name

            // niri still sends the keys here for a moment after it is let go
            onTakesChanged: if (!takes) last.restart()
            // over a window with the whole screen it would cost that window a little on
            // every frame: there it is made when it is needed
            active: takes || last.running || root.on && !Pills.Fullscreen.on(modelData.name)

            property Timer last: Timer { interval: Spec.last }

            PanelWindow {
                screen: loader.modelData
                anchors { top: true; left: true }
                implicitWidth: 1
                implicitHeight: 1
                exclusionMode: ExclusionMode.Ignore
                color: "transparent"
                WlrLayershell.namespace: "pole-mod-keys"
                WlrLayershell.layer: WlrLayer.Overlay
                WlrLayershell.keyboardFocus: loader.takes ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
                mask: Region {}

                TypeAhead {
                    id: ahead
                    name: root.name
                    ahead: true
                    opacity: 0
                    Accessible.name: "Type to search"
                    onActiveFocusChanged: if (activeFocus && loader.takes) Shared.heard = true

                    Connections {
                        target: Shared
                        function onOpenChanged(): void {
                            if (Shared.open === root.name)
                                ahead.start();
                        }
                    }
                }
            }
        }
    }
}
