import QtQuick
import Quickshell
import qs
import qs.kit
import qs.pills

// The minimap, the dock and the paddock on every screen, and what opens above them.
Scope {
    id: root

    // a screen without the pills has no window for them, once they are out of it
    readonly property var wanted: Quickshell.screens.filter(s => Options.bottom !== "off" && !Options.off.includes(s.name))
    property var shown
    property var known: [] // the screens there were a moment ago
    onWantedChanged: {
        shown = Quickshell.screens.filter(s => wanted.includes(s) || (shown ?? []).includes(s));
        leave.restart();
    }
    Timer {
        id: leave
        interval: Motion.delay + Motion.morph + Motion.fade
        onTriggered: {
            root.shown = root.wanted;
            root.known = [...Quickshell.screens];
        }
    }

    Variants {
        model: root.shown ?? []

        Strip { switched: root.known.includes(modelData) }
    }
    Above {}
    Windows {}

    Component.onCompleted: {
        Shared.offer("background apps");
        Sounds.streams; // known before the first menu asks
    }
}
