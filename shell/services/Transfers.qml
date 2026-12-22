pragma Singleton

import QtQuick
import Quickshell

// Copies and downloads that report themselves with `pole call transfers`.
Singleton {
    id: root

    readonly property bool available: true // Pole is the service
    readonly property string why: ""

    property var list: [] // { id, name, done, total, moved, stalled }, oldest first

    signal finished(string id, string name)

    function report(id: string, name: string, done: real, total: real): void {
        const old = list.find(t => t.id === id);
        const now = Date.now();
        const next = { id, name, done, total,
            moved: old && old.done === done ? old.moved : now,
            stalled: old && old.done === done ? old.stalled : false };
        list = old ? list.map(t => t.id === id ? next : t) : list.concat([next]);
    }

    // false when nothing with that id is running
    function finish(id: string): bool {
        const done = list.find(t => t.id === id);
        if (!done)
            return false;
        list = list.filter(t => t.id !== id);
        finished(id, done.name);
        return true;
    }

    Timer {
        interval: Steps.retry
        running: root.list.length > 0
        repeat: true
        onTriggered: {
            const late = t => Date.now() - t.moved >= Steps.stall;
            if (root.list.some(t => late(t) !== t.stalled))
                root.list = root.list.map(t => Object.assign({}, t, { stalled: late(t) }));
        }
    }
}
