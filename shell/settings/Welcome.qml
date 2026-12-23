import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs
import qs.kit
import qs.config
import qs.services
import qs.settings

// The first run: a card under the island, once, when there is no settings file. It
// comes out of the island and sinks back into it. Closing it at any step keeps
// what was picked, and the rest stays as it comes.
Scope {
    id: root

    PersistentProperties {
        id: kept
        property bool open: false
        property int step: 0
        property string steps // with commas: a list does not outlive a reload
        property string output
        reloadableId: "welcome"
    }
    property bool there: kept.open // also while it sinks

    // the island has arrived, and nobody is at the lock
    readonly property bool due: Config.fresh && Shared.started && !Shared.locked
    onDueChanged: if (due && !kept.open) start()
    Component.onCompleted: if (due && !kept.open) start()

    function start(): void {
        NiriFile.refresh();
        // with a key for the launcher, the rest has been seen to
        const keys = NiriFile.why === "" && !Binds.of("launcher toggle");
        kept.steps = `welcome,island,${keys ? "keys," : ""}theme`;
        kept.step = 0;
        kept.output = Niri.focusedWorkspace?.output ?? "";
        there = true;
        kept.open = true;
    }
    function finish(): void {
        kept.open = false;
        Config.keep();
    }

    IpcHandler {
        target: "welcome"

        function open(): void { root.start(); }
        function close(): void { if (kept.open) root.finish(); }
    }

    LazyLoader {
        active: root.there

        PanelWindow {
            id: window

            readonly property bool dark: true // it is the island's
            readonly property real k: Math.min(width, height) / Spec.welcomeFor
            // what you open comes first; the card waits behind it
            readonly property bool waits: Shared.open !== "" || Shared.guest !== null || Shared.locked
            readonly property bool usable: kept.open && !waits

            screen: Quickshell.screens.find(s => s.name === kept.output) ?? Quickshell.screens[0] ?? null
            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }
            exclusionMode: ExclusionMode.Ignore
            color: "transparent"
            mask: Region { item: window.usable ? card : null }
            WlrLayershell.namespace: "pole-welcome"
            WlrLayershell.layer: WlrLayer.Top
            // the windows stay usable: the lines go in one of them
            WlrLayershell.keyboardFocus: usable ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

            Item {
                id: stage
                width: window.width / window.k
                height: window.height / window.k
                scale: window.k
                transformOrigin: Item.TopLeft

                Item {
                    id: card

                    readonly property bool hangs: Shared.hanging[window.screen?.name ?? ""] ?? false
                    readonly property var rest: Shared.resting
                    readonly property real restWidth: (rest.width ?? 0) - (hangs ? 2 * (rest.ear ?? 0) : 0)
                    property real out: 0 // 0 is the island at rest, 1 the card
                    property real tall: view.implicitHeight
                    property bool ready: false // the first height comes at once
                    readonly property real radius: mix(rest.radius ?? 0, Spec.welcomeRadius)

                    function mix(from: real, to: real): real {
                        return from + (to - from) * out;
                    }

                    Component.onCompleted: { out = 1; Qt.callLater(() => ready = true); }
                    Connections {
                        target: kept
                        function onOpenChanged(): void { card.out = kept.open ? 1 : 0; }
                    }
                    onOutChanged: if (out === 0 && !kept.open) Qt.callLater(() => root.there = kept.open)

                    Behavior on out { Morph {} }
                    Behavior on tall {
                        enabled: card.ready
                        Morph {}
                    }

                    anchors.horizontalCenter: parent.horizontalCenter
                    y: mix(hangs ? 0 : rest.top ?? 0, Spec.welcomeTop)
                    width: mix(restWidth, Spec.welcomeWidth)
                    height: mix(rest.height ?? 0, tall)
                    opacity: window.waits ? 0 : 1
                    Behavior on opacity { NumberAnimation { duration: Motion.fade } }

                    Elevation {
                        anchors.fill: parent
                        radius: card.radius
                        elevation: Livery.elevationFloating
                        opacity: card.out // the island has none
                    }
                    Rectangle {
                        anchors.fill: parent
                        radius: card.radius
                        color: Dark.bgFloat
                    }
                    Item {
                        anchors.fill: parent
                        clip: true

                        WelcomeView {
                            id: view
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: Spec.welcomeWidth
                            height: implicitHeight
                            enabled: window.usable
                            opacity: card.out === 1 ? 1 : 0
                            steps: kept.steps.split(",")
                            step: kept.step
                            onWent: step => kept.step = step
                            onFinished: root.finish()
                            Behavior on opacity { NumberAnimation { duration: Motion.fade } }

                            Keys.onEscapePressed: root.finish()
                        }
                    }
                }
            }
        }
    }
}
