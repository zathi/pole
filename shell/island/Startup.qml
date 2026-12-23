pragma Singleton

import QtQuick
import Quickshell
import qs
import qs.kit
import qs.services
import qs.island

// The first time in a session, the island counts what is ready: a stroke for each
// part as it answers, then all of them blue, and the island is there.
Singleton {
    id: root

    property bool playing: false
    property bool flash: false
    property var lit: [] // the strokes that light, one after the other as they answer

    // In the order they show. The wallpaper has no part of its own before Phase
    // 10: its stroke stays unlit, and nothing waits for it.
    readonly property var stages: [Niri.available, Audio.available, Network.available, Notifications.available,
        null, Agenda.ready]
    readonly property var colors: [Livery.signalOk, Livery.signalOk, Livery.signalOk, Livery.signalCaution, Livery.signalCaution,
        Livery.signalCritical]
    readonly property int next: stages.findIndex((s, i) => s === true && !lit.includes(i))
    property bool late: false // whoever has not answered stays dark
    readonly property bool done: late || (next < 0 && !stages.includes(false))

    function play(): void {
        lit = [];
        late = flash = false;
        playing = true;
    }

    Component.onCompleted: {
        if (Options.on && Kept.session !== "" && Kept.data.session !== Kept.session) {
            Kept.set("session", Kept.session);
            if (!Motion.reduced)
                play();
        }
        // the bottom pills wait for this
        if (!playing)
            Shared.started = true;
    }

    Timer {
        interval: Spec.stroke
        running: root.playing && root.next >= 0
        repeat: true
        onTriggered: root.lit = [...root.lit, root.next]
    }
    Timer {
        interval: Spec.startLimit
        running: root.playing
        onTriggered: root.late = true
    }
    SequentialAnimation {
        running: root.playing && root.done
        PauseAnimation { duration: Spec.stroke }
        ScriptAction { script: root.flash = true }
        PauseAnimation { duration: Livery.durationMorph }
        ScriptAction { script: { root.playing = false; Shared.started = true; } }
    }
}
