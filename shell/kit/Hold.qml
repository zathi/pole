import QtQuick
import qs

// Can't be undone. The first press arms it for three seconds; then hold until it
// fills. Let go early and nothing happens. Only what it does: HoldButton is how it
// looks, and a tile that holds has its own look, with HoldFill for how far it is.
Control {
    id: root

    property string text // at rest: "Delete"
    property string verb: text.charAt(0).toLowerCase() + text.slice(1) // "Hold to <verb>"
    property bool armed: false
    property real progress: 0 // of the hold
    property real remaining: 0 // of the armed time
    readonly property bool holding: hold.running
    readonly property string asks: "Hold to " + verb
    readonly property string says: armed ? asks : text
    property bool spent: false // the press that confirmed it is still down

    signal confirmed

    function disarm(): void {
        hold.stop();
        armed = false;
        progress = 0;
    }

    Accessible.role: Accessible.Button
    Accessible.name: says

    onHeldChanged: {
        if (demo !== "")
            return;
        if (held)
            spent = false;
        if (!held) {
            hold.stop();
            progress = 0;
        } else if (armed) {
            hold.restart();
        }
    }
    // the press that arms it must end before a hold counts
    onClicked: if (!armed && !spent) { armed = true; expire.restart(); }
    onActiveFocusChanged: if (!activeFocus) disarm()

    // timers, not movement: they run with reduced motion too
    NumberAnimation {
        id: hold
        target: root
        property: "progress"
        from: 0
        to: 1
        duration: Livery.durationHold
        onFinished: {
            root.disarm();
            root.spent = true;
            root.confirmed();
        }
    }
    NumberAnimation {
        id: expire
        target: root
        property: "remaining"
        from: 1
        to: 0
        duration: Livery.durationArmed
        paused: running && root.holding
        onFinished: root.armed = false
    }
}
