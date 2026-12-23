pragma Singleton

import Quickshell
import qs

// Which colours a part wears: the theme's. A window that is black in every theme,
// as standby is, says so once with `property bool dark: true`, and every part in it
// follows. The lock's surface is no such window, so a part with none is on the lock;
// a window that shows the lock says `property bool locks: true`.
Singleton {
    // the island, the pills and the password on the lock. Dark, and always so at the
    // login, unless the lock says that you let it follow the theme.
    property bool lockFollows: false
    readonly property var lock: lockFollows ? Livery : Dark

    function of(window: var): var {
        return !window || window.locks ? lock : window.dark ? Dark : Livery;
    }
}
