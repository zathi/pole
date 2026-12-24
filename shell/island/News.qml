pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs
import qs.services
import qs.island

// Small things the shell itself has to say: ready, charging, running out, and
// time for a break.
Singleton {
    id: root

    property bool on: false

    // ── ready ────────────────────────────────────────────────────────────
    function finished(text: string, silent: bool): void {
        if (on)
            Moments.show({ key: "finished", kind: "finished", what: { text }, hold: Spec.finishedHold, silent });
    }
    Connections {
        target: Shared
        function onFinished(text: string): void { root.finished(text, false); }
        function onCaptured(text: string): void { root.finished(text, true); }
        function onSoon(key: string, text: string): void {
            if (root.on)
                Moments.show({ key, kind: "finished", what: { text }, hold: Spec.soonHold });
        }
    }
    Connections {
        target: Transfers
        function onFinished(id: string, name: string): void { root.finished(`${name} ready`, false); }
    }

    // ── battery ──────────────────────────────────────────────────────────
    readonly property bool charging: Power.charging
    property bool settled: false // what is true when Pole starts is not news
    Timer {
        interval: Spec.settle
        running: root.on
        onTriggered: root.settled = true
    }
    onChargingChanged: {
        if (charging)
            Moments.end("battery");
        if (charging && on && settled)
            Moments.show({ key: "charging", kind: "charging", what: { percent: Power.percent }, hold: Spec.chargingHold });
    }
    readonly property bool dying: Power.unplugged && !charging && Power.percent <= Spec.batteryCritical
    // the first answer of a battery is 0, before the true one
    readonly property int left: dying && settled ? Power.percent : -1
    // at 5 %, and again at every percent it loses
    onLeftChanged: tellBattery()
    onOnChanged: tellBattery()
    function tellBattery(): void {
        if (on && left >= 0)
            Moments.show({ key: "battery", kind: "critical", hold: Options.closeAfter,
                what: { text: `Battery ${left}% · plug in`, value: Power.minutes > 0 ? `${Power.minutes} min` : "" } });
    }

    // ── a device ─────────────────────────────────────────────────────────
    // It has no card, only a sound. A Bluetooth one also brings an output, which is not a
    // second device, and what a program makes is none at all
    readonly property list<string> connected: Bluetooth.devices.filter(d => d.connected).map(d => d.address)
    readonly property list<string> outputs: Audio.sinks.map(n => n.name).filter(name => name.startsWith("alsa_output"))
    property var there: []
    onConnectedChanged: meet()
    onOutputsChanged: meet()
    function meet(): void {
        const now = [...connected, ...outputs];
        if (on && now.some(id => !there.includes(id)))
            Chimes.play("device");
        there = now;
    }

    // ── disk ─────────────────────────────────────────────────────────────
    property var full: ({}) // by place: it was said, and is still so
    function readDisk(text: string): void {
        const now = Object.assign({}, full);
        for (const line of text.trim().split("\n").slice(1)) {
            const [, avail, place] = line.match(/^\s*(\d+)\s+(.+)$/) ?? [];
            if (!place)
                continue;
            if (Number(avail) >= 2 * Spec.diskLow)
                delete now[place];
            else if (Number(avail) < Spec.diskLow && !now[place]) {
                now[place] = true;
                Moments.show({ key: "disk " + place, kind: "critical", hold: Options.closeAfter,
                    what: { text: `${place} almost full`, value: `${Math.floor(avail / 1e6)} MB free` } });
            }
        }
        full = now;
    }
    Timer {
        interval: Spec.diskEvery
        running: root.on
        repeat: true
        triggeredOnStart: true
        onTriggered: disk.running = true
    }
    Process {
        id: disk
        command: ["df", "-B1", "--output=avail,target", "/", Quickshell.env("HOME")]
        stdout: StdioCollector { onStreamFinished: root.readDisk(text) }
    }

    // ── a break ──────────────────────────────────────────────────────────
    property real used: 0 // ms of use since the last break
    property real snoozed: 0 // when to say it again, after "later"
    property real tick: 0
    readonly property bool away: idle.isIdle || Shared.locked
    onAwayChanged: if (away) rested()

    function rested(): void {
        used = snoozed = 0;
        Moments.end("break");
        keep();
    }
    function later(): void {
        snoozed = Date.now() + Spec.snooze;
        Moments.end("break");
        keep();
    }
    function keep(): void {
        Kept.set("break", { used, snoozed, at: Date.now() });
    }
    function count(): void {
        const now = Date.now();
        // a hole in the count is a sleeping computer
        if (now - tick > Spec.breakIdle)
            rested();
        else if (!away)
            used += now - tick;
        tick = now;
        if (!away && (used >= Options.breakEvery || (snoozed > 0 && now >= snoozed))) {
            used = snoozed = 0;
            Moments.show({ key: "break", kind: "break", hold: Spec.breakHold });
        }
        keep();
    }
    Component.onCompleted: {
        tick = Date.now();
        const kept = Kept.data.break;
        if (kept && tick - kept.at < Spec.breakIdle) {
            used = kept.used;
            snoozed = kept.snoozed;
        }
    }
    Timer {
        interval: Spec.breakCount
        running: root.on && Options.breakEvery > 0
        repeat: true
        onTriggered: root.count()
    }
    IdleMonitor {
        id: idle
        enabled: root.on && Options.breakEvery > 0
        timeout: Spec.breakIdle / 1000
    }
}
