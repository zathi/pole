import QtQuick
import Quickshell
import qs.settings

// The parts of the corner, and the screens the pills are on.
Cards {

    Parts {
        at: "right"
        name: "cornerOff"
        label: "Right corner"
        parts: [["apps", "Background apps", "Their number, and the ones you pinned"], ["bell", "Notifications", ""],
            ["network", "Network", ""], ["volume", "Volume", "The wheel over it changes it"], ["clock", "Time", ""], ["date", "Date", ""]]
    }
    Parts {
        at: "right"
        name: "pillsOff"
        label: "Screens"
        parts: Quickshell.screens.map(s => [s.name, s.name, "Off, the launcher opens from the island there"])
    }
}
