pragma Singleton

import Quickshell
import qs

// The colours of the shell where a banner draws it: the ones its real parts wear.
// They are chosen only here, so that the drawings change with them.
Singleton {
    readonly property var shell: Dark
}
