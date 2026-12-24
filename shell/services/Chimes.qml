pragma Singleton

import QtQuick
import Quickshell
import qs
import qs.config

// Pole's own sounds. A surface says what happened, with play() or
// step(), and only here is it decided whether it is heard: once, more quietly, or not.
Singleton {
    id: root

    property bool playing: false // a game has a screen to itself. Written by the island
    // why there is none now, for every sound. A new reason goes here
    readonly property string silence: playing && !Shared.locked ? "a game"
        : Shared.recording > 0 || Casts.recording || Casts.streaming ? "recording"
        : Config.now.quiet ? "quiet" : ""

    readonly property int apart: 2000 // between two of the same kind
    readonly property int held: 350 // a step this soon after the last is of the same press
    readonly property int pace: 80 // never two steps closer than this
    readonly property int again: 5000 // the panel opened twice in this
    readonly property int lampPace: 200 // as the lock's, for the preview
    readonly property int settling: 10000 // devices come back by themselves after a start or a sleep

    // the files leave room above livery's loudness, which 70 gives
    function gain(volume: real): real {
        return Math.pow(volume / 100, 1.5);
    }

    property var last: ({}) // when each was heard
    property int steps: 0 // in a row
    property real stepped: -1000

    function since(name: string): real {
        return clock.elapsedMs() - (last[name] ?? -Infinity);
    }
    function play(name: string): void {
        // behind the lock nothing shows but the lock itself
        const why = silence || (Shared.locked && !["lamp", "unlocked"].includes(name) ? "locked" : "")
            || (name === "device" && settle.running ? "settling" : "")
            || (["arrive", "critical", "finished", "device"].includes(name) && since(name) < apart ? "too soon" : "")
            // what needs you is heard to its end
            || (!["critical", "lamp"].includes(name) && voices.item?.sounds("critical") ? "critical" : "");
        if (why !== "") {
            console.debug(log, "no", name, why);
            return;
        }
        sound(name, name === "panel" && since(name) < again ? 0.5 : 1);
    }
    // a key of the volume that moved it; full: it arrived at the highest it goes
    function step(full: bool): void {
        const now = clock.elapsedMs(), gap = now - stepped;
        steps = gap < held ? steps + 1 : 0;
        stepped = now;
        if (silence !== "" || Shared.locked)
            console.debug(log, "no step", silence || "locked");
        else if (full)
            sound("max", 1);
        else if (since("step") >= pace)
            sound("step", Math.max(0.4, 1 - 0.12 * steps));
    }
    function sound(name: string, part: real): void {
        if (!voices.item)
            return;
        last[name] = clock.elapsedMs();
        console.debug(log, "play", name, part.toFixed(2));
        voices.item.play(name, gain(Config.now.soundVolume) * part);
    }
    // the machine woke up
    function woke(): void {
        settle.restart();
    }

    // For the settings: in a style and at a volume not saved yet, whatever is silent. name
    // is one of play()'s, or "unlock" for the lamps and what follows. A new one cuts the last.
    function preview(name: string, style: string, volume: real): void {
        lamps.stop();
        voices.item?.stop();
        trial.item?.stop();
        trial.style = style;
        trial.active = true;
        done.restart();
        lamps.volume = volume;
        console.debug(log, "preview", name, style, volume);
        if (name === "unlock") {
            lamps.lit = 0;
            lamps.restart();
        } else {
            trial.item?.play(name, gain(volume));
        }
    }
    Timer {
        id: lamps
        property int lit: 0
        property real volume: 0
        interval: root.lampPace
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            trial.item?.play(++lit > 5 ? "unlocked" : "lamp", root.gain(volume));
            if (lit > 5)
                stop();
        }
    }
    Timer { // the style tried last goes once nobody asks for it
        id: done
        interval: 10000
        onTriggered: trial.active = false
    }

    LoggingCategory {
        id: log
        name: "pole.sounds"
        defaultLogLevel: LoggingCategory.Warning
    }
    ElapsedTimer { id: clock }
    Timer {
        id: settle
        interval: root.settling
        running: true
    }

    // Nothing is loaded with the sounds off, nor before there is an output, as at login: Qt
    // would complain once for each
    LazyLoader {
        id: voices
        active: Config.now.sounds && Audio.available
        source: "Voices.qml"
        onItemChanged: if (item) item.style = Qt.binding(() => Config.now.soundStyle)
    }
    LazyLoader {
        id: trial
        property string style: "soft"
        source: "Voices.qml"
        onItemChanged: if (item) item.style = Qt.binding(() => trial.style)
    }
}
