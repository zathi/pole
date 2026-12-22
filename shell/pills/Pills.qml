import QtQuick
import Quickshell
import qs
import qs.pills

// The minimap, the dock and the paddock on every screen, and what opens above them.
Scope {
    Variants {
        model: Quickshell.screens

        Strip {}
    }
    Above {}
    Windows {}

    Component.onCompleted: {
        Shared.offer("background apps");
        Sounds.streams; // known before the first menu asks
    }
}
