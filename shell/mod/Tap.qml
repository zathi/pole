import QtQuick
import Quickshell
import Quickshell.Io
import qs.mod
import qs.services

// Mod tapped on its own. pole-mod hears of the Super keys and of nothing else; when
// it is not running, niri and the windows have Super to themselves.
Scope {
    id: root

    property bool on: false
    property int failed: 0
    readonly property bool ready: helper.ready

    signal tapped

    onOnChanged: {
        failed = 0;
        helper.running = on;
    }
    Component.onCompleted: helper.running = on

    Tied {
        id: helper
        property bool ready: false

        program: ["pole-mod", String(Spec.tap)]
        stdout: SplitParser {
            onRead: line => {
                if (line === "ready") {
                    helper.ready = true;
                    root.failed = 0;
                } else if (line === "tap" && root.on) {
                    root.tapped();
                }
            }
        }
        onExited: {
            if (!ready)
                root.failed++;
            ready = false;
            if (root.on && root.failed < Spec.tries)
                again.start();
        }
    }
    Timer {
        id: again
        interval: Steps.retry
        onTriggered: if (root.on) helper.running = true
    }
}
