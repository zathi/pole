pragma Singleton

import Quickshell

// How much larger than livery's the text is, for who needs it. Only in a window that
// says it has the room, with `property bool grows: true`: the island and the lock
// have fixed sizes. shell/settings sets it.
Singleton {
    property real scale: 1

    function of(window: var): real {
        return window?.grows ? scale : 1;
    }
}
