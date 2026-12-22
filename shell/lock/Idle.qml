import QtQuick
import Quickshell
import Quickshell.Wayland

// Nobody has touched anything for some minutes. A running monitor in Quickshell
// 0.3.2 keeps the time it started with, so it starts again when that changes.
Scope {
    id: root

    property bool on: true
    property real minutes
    readonly property bool is: monitor.isIdle

    onMinutesChanged: {
        monitor.fresh = false;
        Qt.callLater(() => monitor.fresh = true);
    }

    IdleMonitor {
        id: monitor
        property bool fresh: true
        enabled: root.on && root.minutes > 0 && fresh
        timeout: root.minutes * 60
    }
}
