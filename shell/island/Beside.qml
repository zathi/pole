pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import qs.kit
import qs.services
import qs.island

// What runs beside the island: on the left what you listen to, on the right who
// watches the screen.
Singleton {
    id: root

    property bool on: false

    // ── left ─────────────────────────────────────────────────────────────
    property bool forgotten: false // paused for ten minutes
    readonly property bool music: Players.available && !forgotten
    // the last four moments of sound, newest on the right
    readonly property var still: [0.5, 1, 0.65, 0.85]
    property var bars: still

    Timer {
        interval: Spec.pausedFor
        running: root.on && Players.available && !Players.playing
        onTriggered: root.forgotten = true
    }
    Connections {
        target: Players
        function onPlayingChanged(): void { root.forgotten = false; }
    }
    PwNodePeakMonitor {
        id: ear
        node: Audio.sink
        enabled: listen.running
    }
    Timer {
        id: listen
        interval: Spec.levelEvery
        running: root.on && Players.playing && Audio.available && !Motion.reduced
        repeat: true
        onRunningChanged: if (!running) root.bars = root.still
        onTriggered: root.bars = [...root.bars.slice(1), Math.min(1, ear.peak)]
    }

    // ── right ────────────────────────────────────────────────────────────
    readonly property bool recording: cast !== null
    readonly property var cast: Casts.list.find(c => c.live) ?? null
    readonly property string who: cast?.app ?? ""
    property real since: 0
    readonly property string time: {
        const s = Math.max(0, Math.floor((clock.date - since) / 1000));
        const h = Math.floor(s / 3600);
        return (h ? `${h}:` : "") + `${Dates.two(Math.floor(s / 60) % 60)}:${Dates.two(s % 60)}`;
    }

    // The window of the app that watches. Pole stops only what it started, so for
    // another app's stream it can only take you there.
    readonly property var window: {
        if (!cast)
            return null;
        const pid = Number(Casts.watcher(cast)?.properties["application.process.id"] ?? cast.pid ?? 0);
        const name = who.toLowerCase();
        const all = Object.values(Niri.windows);
        return all.find(w => pid > 0 && w.pid === pid)
            ?? all.find(w => name !== "" && (w.app_id ?? "").toLowerCase().split(/[.-]/).includes(name.split(" ")[0])) ?? null;
    }
    function show(): void {
        if (window)
            Niri.focusWindow(window.id);
    }

    onRecordingChanged: tell()
    onOnChanged: tell()
    function tell(): void {
        if (!on)
            return;
        if (recording) {
            // the same stream as before a restart keeps its time
            const kept = Kept.data.recording;
            const stream = cast.stream_id;
            const known = kept?.stream === stream && kept.session === Kept.session;
            since = known ? kept.since : Date.now();
            Kept.set("recording", { stream, since, session: Kept.session });
            if (!known) Moments.show({ key: "recording", kind: "recording", hold: Spec.recordingHold });
        } else {
            Moments.end("recording");
        }
    }

    SystemClock {
        id: clock
        enabled: root.recording
        precision: SystemClock.Seconds
    }
}
