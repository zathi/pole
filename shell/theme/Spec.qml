pragma Singleton

import Quickshell

// The theme's own times, in ms.
Singleton {
    // ours: a photograph that takes longer than this is not waited for
    readonly property int late: 600
}
