import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Notifications
import qs
import qs.services
import qs.lock

// The dark screen before the lock. Any input wakes it, and so does something
// critical. A video, a call or keep awake hold it back through the compositor.
Scope {
    id: root

    required property bool locked // the lock shows it itself, above everything
    property bool woken: false

    // niri does not tell about what Pole records itself
    readonly property bool busy: Niri.casts.some(cast => cast.is_active) || Shared.recording > 0
        || (Players.playing && fullscreen)
    readonly property bool fullscreen: {
        const window = Niri.focusedWindow;
        const screen = Quickshell.screens.find(s => s.name === Niri.focusedWorkspace?.output);
        const size = window?.layout.window_size;
        return Boolean(size && screen) && size[0] >= screen.width && size[1] >= screen.height;
    }
    readonly property bool on: Options.standby && idle.is && !woken && !busy

    Idle {
        id: idle
        on: Options.standby
        minutes: Options.standbyAfter
        onIsChanged: root.woken = false
    }
    Connections {
        target: Notifications
        function onArrived(notification: Notification): void {
            if (notification.urgency === NotificationUrgency.Critical)
                root.woken = true;
        }
    }

    Variants {
        model: root.on && !root.locked ? Quickshell.screens : []

        PanelWindow {
            required property ShellScreen modelData
            property bool dark: true

            screen: modelData
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            color: Dark.bgFloat
            WlrLayershell.namespace: "pole-standby"
            WlrLayershell.layer: WlrLayer.Overlay
            // the key that wakes it is not typed into the window behind
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

            StandbyScreen { anchors.fill: parent }
        }
    }
}
