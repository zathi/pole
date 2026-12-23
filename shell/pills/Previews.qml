pragma Singleton

import QtQuick
import Quickshell
import qs.pills

// Which app of the dock shows its windows. The pointer rests on it for a moment;
// after that, going to the next app or to the previews keeps them open.
Singleton {
    id: root

    property string key // the app, or "" when there is nothing to see
    property string output
    property real at // the middle of the app, from the left of its screen
    property bool held: false // the pointer is on the previews
    readonly property bool open: key !== ""

    property var next: null // { key, output, at }: the app under the pointer

    function point(app: string, screen: string, x: real): void {
        if (!Options.previews)
            return;
        next = { key: app, output: screen, at: x };
        leave.stop();
        if (open)
            show();
        else
            wait.restart();
    }
    function unpoint(app: string): void {
        if (next?.key !== app)
            return;
        next = null;
        wait.stop();
        leave.restart();
    }
    function show(): void {
        if (!next || (Apps.all[next.key]?.windows.length ?? 0) < 2)
            return close();
        output = next.output;
        at = next.at;
        key = next.key;
    }
    // until the pointer comes back to an app
    function close(): void {
        wait.stop();
        key = "";
    }

    onHeldChanged: held ? leave.stop() : leave.restart()

    Timer {
        id: wait
        interval: Options.previewAfter
        onTriggered: root.show()
    }
    // time to cross the gap between the dock and the previews
    Timer {
        id: leave
        interval: Spec.previewLinger
        onTriggered: if (!root.held && !root.next) root.close()
    }
}
