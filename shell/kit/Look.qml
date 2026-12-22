pragma Singleton

import Quickshell
import qs

// Which colours a part wears. A window that is black in every theme says so
// once, with `property bool dark: true`, and every part in it follows. The lock's
// surface is no such window, so a part with none is on black too.
Singleton {
    function of(window: var): var {
        return !window || window.dark ? Dark : Livery;
    }
}
