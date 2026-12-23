import QtQuick
import Quickshell
import Quickshell.Wayland
import qs
import qs.kit
import qs.services
import qs.lock

// What else happens when nobody has touched anything for some minutes: the screen
// gets darker, and the computer sleeps. Both are off until you pick a time. What
// keeps the screen on holds them back, and the minutes start again once it ends.
Scope {
    id: root

    required property bool locked
    required property bool busy // a video, a shared screen or a recording: see Standby.qml
    required property bool fullscreen // a game is played without the keyboard, too

    readonly property bool held: busy || Audio.listeners.length > 0 || fullscreen && !locked

    Idle {
        id: dim
        on: !root.held && !root.locked
        minutes: Options.dimAfter
    }
    Idle {
        on: !root.held && !Players.playing // music stops with the computer
        minutes: Options.suspendAfter
        // the lock comes first where it is on: Logind.qml holds the sleep for it
        onIsChanged: if (is) Quickshell.execDetached(["systemctl", "suspend"])
    }

    Variants {
        model: Options.dimAfter > 0 ? Quickshell.screens : []

        PanelWindow {
            id: window

            required property ShellScreen modelData
            property bool dark: true

            screen: modelData
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            color: "transparent"
            visible: veil.opacity > 0
            mask: Region {} // what wakes it goes where it was going
            WlrLayershell.namespace: "pole-dim"
            WlrLayershell.layer: WlrLayer.Overlay

            Rectangle {
                id: veil
                anchors.fill: parent
                color: Dark.bgGround
                opacity: dim.is && dim.on ? Spec.veil : 0
                Behavior on opacity { NumberAnimation { duration: Motion.morph } }
            }
        }
    }
}
