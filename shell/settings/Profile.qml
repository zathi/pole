pragma Singleton

import Quickshell
import qs

// The colour of a power profile: a choice, not a state.
Singleton {
    function flag(name: string, look: var): var {
        return name === "performance" ? look.signalCritical : name === "balanced" ? look.signalCaution : look.textPrimary;
    }
}
