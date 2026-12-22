import Quickshell
import qs.pills

// The minimap, the dock and the paddock on every screen, and what opens above them.
Scope {
    Variants {
        model: Quickshell.screens

        Strip {}
    }
    Above {}
}
