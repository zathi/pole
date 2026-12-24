pragma Singleton

import QtQuick
import Quickshell
import qs.services
import qs.island

// Volume and brightness as moments, whoever changed them.
Singleton {
    id: root

    property bool on: false
    property int pushes: 0 // steps past an end, for the kerb

    function show(what: string): void {
        // it would come too late if it waited for what you opened
        if (on && !Moments.held)
            Moments.show({ key: "level", kind: "level", what, hold: Options.levelFor });
    }
    // false at an end: the kerb takes it
    function volume(up: bool, fine: bool): void {
        const was = Audio.volume, moved = Audio.step(up, fine);
        show("volume");
        if (!moved)
            pushes++;
        else if (on && Moments.shown.some(m => m.kind === "level"))
            Chimes.step(up && Audio.after(was, up, fine) >= Audio.limit);
    }
    function mute(): void {
        Audio.mute(!Audio.muted);
        show("volume");
    }
    function brightness(up: bool, fine: bool): void {
        if (!Backlight.available)
            return;
        const moved = Backlight.step(up, fine);
        show("brightness");
        if (!moved)
            pushes++;
    }

    // the first values, and another device's, are not a change you made
    property bool heard: false
    function listen(): void {
        heard = false;
        settle.restart();
    }

    Component.onCompleted: listen()

    Timer {
        id: settle
        interval: Spec.settle
        onTriggered: root.heard = Audio.available
    }
    Connections {
        target: Audio
        function onAvailableChanged(): void { root.listen(); }
        function onSinkChanged(): void { root.listen(); }
        function onVolumeChanged(): void { if (root.heard) root.show("volume"); }
        function onMutedChanged(): void { if (root.heard) root.show("volume"); }
    }
    Connections {
        target: Backlight
        property int known: -1
        function onPercentChanged(): void {
            if (known >= 0)
                root.show("brightness");
            known = Backlight.percent;
        }
    }
}
