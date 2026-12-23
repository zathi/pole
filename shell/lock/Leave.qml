import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import qs
import qs.kit
import qs.lock

// The way out: the whole lock shrinks into the island. The compositor shows nothing
// but the lock while it is locked, so this is a copy of it on an ordinary layer,
// drawn while the password is checked and seen only once the lock is gone. Nothing
// waits for it: a screen where it is not ready in time just shows the desktop.
Scope {
    id: root

    required property QtObject auth
    required property bool wanted // the password is being checked, or was right
    property bool going: false

    function go(): void {
        going = !Motion.reduced;
    }

    Variants {
        model: (root.wanted || root.going) && !Motion.reduced ? Quickshell.screens : []

        PanelWindow {
            id: window

            required property ShellScreen modelData
            readonly property real k: Math.min(width, height) / Spec.height
            property bool locks: true
            property bool drawn: false
            property bool missed: false
            property real gone: 0 // 0 is the whole screen, 1 the island
            property real end: 0

            function mix(from: real, to: real): real {
                return from + (to - from) * gone;
            }

            screen: modelData
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            color: "transparent"
            mask: Region {} // clicks and keys are the windows'
            WlrLayershell.namespace: "pole-unlock"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

            Item {
                id: all

                anchors.fill: parent
                visible: !window.missed
                opacity: 1 - window.end

                Connections {
                    target: all.Window.window
                    function onFrameSwapped(): void { window.drawn = true; }
                }
                Connections {
                    target: root
                    function onGoingChanged(): void {
                        if (!root.going)
                            return;
                        window.missed = !window.drawn;
                        steady.start();
                    }
                }
                // Behind the lock the compositor hardly asks for frames, and the first one
                // comes late. It moves once they come one after the other.
                FrameAnimation {
                    id: steady
                    property int quick: 0
                    onTriggered: {
                        quick = frameTime < Spec.quick ? quick + 1 : 0;
                        if (quick < Spec.steady && currentFrame < 3 * Spec.steady)
                            return;
                        stop();
                        suck.start();
                    }
                }

                LockScreen {
                    id: lock
                    width: parent.width
                    height: parent.height
                    auth: root.auth
                    output: window.modelData.name
                    island: false
                }
                ClippingRectangle {
                    id: hole

                    x: (parent.width - width) / 2
                    y: window.mix(0, island.y)
                    width: window.mix(parent.width, island.width)
                    height: window.mix(parent.height, island.height)
                    color: "transparent"
                    topLeftRadius: island.hangs ? 0 : window.mix(0, island.radius)
                    topRightRadius: topLeftRadius
                    bottomLeftRadius: window.mix(0, island.radius)
                    bottomRightRadius: bottomLeftRadius

                    ShaderEffectSource {
                        readonly property real k: Math.max(hole.width / all.width, hole.height / all.height)

                        anchors.horizontalCenter: parent.horizontalCenter
                        width: all.width * k
                        height: all.height * k
                        sourceItem: lock
                        hideSource: true
                        live: !root.going // as it was when the password was right
                        mipmap: true
                    }
                    Rectangle {
                        anchors.fill: parent
                        color: island.ground
                        opacity: Math.max(0, (window.gone - Spec.swallow) / (1 - Spec.swallow))
                    }
                }
                Lamps {
                    id: island
                    anchors.horizontalCenter: parent.horizontalCenter
                    output: window.modelData.name
                    lit: root.auth.lit
                    k: window.k
                    lamps: 1 - window.gone
                }
            }

            SequentialAnimation {
                id: suck

                Morph { target: window; property: "gone"; from: 0; to: 1; duration: Motion.ms(Spec.leave) }
                // the island itself is under it by now, unless a window covers it
                NumberAnimation { target: window; property: "end"; from: 0; to: 1; duration: Motion.fade }
                ScriptAction { script: root.going = false }
            }
        }
    }
    Timer { // whatever happens to a screen, nothing stays over the windows
        interval: 3 * Spec.leave
        running: root.going
        onTriggered: root.going = false
    }
}
