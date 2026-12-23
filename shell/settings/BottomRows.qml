import QtQuick
import Quickshell
import qs.settings

// The parts of the corner, and the screens the pills are on.
Column {
    spacing: Spec.gap

    Parts {
        width: parent.width
        name: "cornerOff"
        label: "right corner"
        parts: [["apps", "background apps", "their number, and the ones you pinned"], ["bell", "notifications", ""],
            ["network", "network", ""], ["volume", "volume", "the wheel over it changes it"], ["clock", "time", ""], ["date", "date", ""]]
    }
    Parts {
        width: parent.width
        name: "pillsOff"
        label: "screens"
        parts: Quickshell.screens.map(s => [s.name, s.name, "off, the launcher opens from the island there"])
    }
}
