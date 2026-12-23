pragma Singleton

import QtQuick
import Quickshell
import qs.services
import qs.island

// What wants the island, one at a time. A more important moment pushes the
// current one aside, and that one comes back with the time it had left.
Singleton {
    id: root

    // most important first ("priority"). The first two are always so
    // the others are yours to order, and one that is not here does not show
    readonly property var order: ["critical", "recording", ...Options.moments]

    // { key, kind, what, output, hold, left }; hold 0 stays until something ends it
    property var list: []
    property bool held: false // you opened something: moments wait
    property bool pinned: false // the pointer is on it, or you are answering
    readonly property var current: held ? null : list[0] ?? null

    property string last // the one whose clock ran last
    property real since: 0

    // the screen you are looking at
    function here(): string {
        return Niri.focusedWorkspace?.output ?? Quickshell.screens[0]?.name ?? "";
    }

    // where a moment goes: there, or on a screen where the island rests
    function place(): string {
        const there = here();
        return !Options.off.includes(there) ? there : Quickshell.screens.find(s => !Options.off.includes(s.name))?.name ?? there;
    }
    // the page the full island opens on
    function page(): string {
        const last = Kept.data.page;
        return Options.page !== "last" ? Options.page : ["space", "music", "calendar"].includes(last) ? last : "space";
    }

    // Showing a key again keeps its place and gives it its full time back.
    function show(moment: var): void {
        if (!order.includes(moment.kind))
            return;
        stop();
        const next = Object.assign({ output: place(),
            hold: 0, what: null }, moment);
        next.left = next.hold;
        const at = list.findIndex(m => m.key === next.key);
        if (at >= 0) {
            next.output = list[at].output;
            list = list.map((m, i) => i === at ? next : m);
            return;
        }
        const rank = m => order.indexOf(m.kind);
        const before = list.filter(m => rank(m) <= rank(next));
        list = [...before, next, ...list.slice(before.length)];
    }

    function end(key: string): void {
        if (!list.some(m => m.key === key))
            return;
        stop();
        list = list.filter(m => m.key !== key);
    }

    function stop(): void {
        if (!clock.running)
            return;
        clock.stop();
        list[0].left = Math.max(1, list[0].left - (Date.now() - since));
    }

    function go(): void {
        const first = list[0];
        if (!first || held || pinned || first.hold === 0)
            return;
        // back from waiting: at least two seconds, never more than its own time
        if (first.key !== last)
            first.left = Math.min(first.hold, Math.max(first.left, Spec.heldMin));
        last = first.key;
        since = Date.now();
        clock.interval = first.left;
        clock.restart();
    }

    onOrderChanged: {
        stop();
        const rank = m => order.indexOf(m.kind);
        list = list.filter(m => rank(m) >= 0).sort((a, b) => rank(a) - rank(b));
    }
    readonly property bool on: Options.speaks
    onOnChanged: {
        if (on)
            return;
        stop();
        list = [];
    }
    onListChanged: go()
    onPinnedChanged: pinned ? stop() : go()
    onHeldChanged: {
        if (held)
            stop();
        last = "";
        go();
    }

    Timer {
        id: clock
        onTriggered: root.end(root.list[0]?.key ?? "")
    }
}
