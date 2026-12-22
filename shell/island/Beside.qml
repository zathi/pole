pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import qs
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
    // Pole's own recording wins: one of a window is a stream of niri's too.
    readonly property bool own: Shared.recording > 0
    readonly property bool recording: own || cast !== null
    readonly property var cast: own ? null : Casts.list.find(c => c.live && (!ours || c.stream_id === before)) ?? null
    readonly property var stream: cast?.stream_id ?? null
    readonly property string who: cast?.app ?? ""
    property real since: 0

    // Its stream may come a little before the recording and outlive it: a new one
    // around then is not somebody else's.
    property bool ours: false
    property var before: null // the stream that was here already
    Timer {
        interval: Spec.castSettle
        running: root.ours && !root.own
        onTriggered: root.ours = false
    }
    onOwnChanged: {
        if (own) {
            ours = true;
            if (Shared.recording - (Kept.data.recording?.since ?? 0) < Spec.castSettle)
                Kept.set("recording", null);
            before = Kept.data.recording?.stream ?? null;
        }
        tell();
    }
    // the same stream as before a restart, or before our recording
    function known(c: var): bool {
        const kept = Kept.data.recording;
        return kept?.stream === c.stream_id && kept.session === Kept.session;
    }
    function stop(): void {
        if (own)
            Shared.stopRecording();
    }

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

    onStreamChanged: tell()
    onOnChanged: tell()
    function tell(): void {
        if (!on)
            return;
        if (own) {
            if (since === Shared.recording)
                return;
            since = Shared.recording;
            Moments.show({ key: "recording", kind: "recording", hold: Spec.recordingHold });
        } else if (cast) {
            // the same stream as before keeps its time
            const same = known(cast);
            since = same ? Kept.data.recording.since : Date.now();
            Kept.set("recording", { stream: cast.stream_id, since, session: Kept.session });
            if (!same) Moments.show({ key: "recording", kind: "recording", hold: Spec.recordingHold });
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
