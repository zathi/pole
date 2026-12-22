pragma Singleton

import Quickshell

// What Settings will change, each with its default (Phase 8).
Singleton {
    // Island & bar
    property string shape: "auto" // auto, island, notch
    property bool reserves: true // keeps windows below the top strip
    property int closeAfter: Spec.openHold

    // Calendar
    property list<string> calendars: [`${Quickshell.env("XDG_DATA_HOME") || Quickshell.env("HOME") + "/.local/share"}/pole/calendars`]
    property list<string> addresses: [] // yours: an invite comes from someone else
}
