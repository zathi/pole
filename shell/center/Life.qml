import QtQuick
import qs.island as Island

// How long a card in the corner has left. It stops under the pointer, and what waited
// comes back for at least two seconds, as on the island.
Item {
    id: root

    property var moment // of island/Moments.qml, or null
    property bool paused: false
    property var timed: null // the one the clock runs for
    property real since: 0

    function follow(): void {
        if (timed) {
            timed.left = Math.max(1, timed.left - (Date.now() - since));
            timed = null;
        }
        clock.stop();
        // what is critical stays until you dismiss it
        if (!moment || paused || moment.hold === 0 || Island.Notes.critical(moment))
            return;
        timed = moment;
        since = Date.now();
        clock.interval = Math.min(moment.hold, Math.max(moment.left, Island.Spec.heldMin));
        clock.restart();
    }

    onMomentChanged: follow()
    onPausedChanged: follow()
    Component.onCompleted: follow()

    Timer {
        id: clock
        onTriggered: {
            const key = root.moment?.key;
            root.timed = null;
            if (key !== undefined)
                Island.Moments.end(key);
        }
    }
}
