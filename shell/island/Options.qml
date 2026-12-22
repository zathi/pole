pragma Singleton

import Quickshell

// What Settings will change, each with its default (Phase 8).
Singleton {
    // Island & bar
    property string shape: "auto" // auto, island, notch
    property bool reserves: true // keeps windows below the top strip
    property bool returnsOver: true // hidden, it comes back over the windows; false pushes them down
    property int closeAfter: Spec.openHold
    property int breakEvery: 7200000 // 0 is off
    property list<string> games: [] // app ids that are games too
    property bool followSaver: true // power saver also stops the animations

    // Calendar
    property list<string> calendars: [`${Quickshell.env("XDG_DATA_HOME") || Quickshell.env("HOME") + "/.local/share"}/pole/calendars`]
    property list<string> addresses: [] // yours: an invite comes from someone else
}
