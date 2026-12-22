pragma Singleton

import Quickshell

// What Settings › Island & bar will change, each with its default (Phase 8).
Singleton {
    property string shape: "auto" // auto, island, notch
    property bool reserves: true // keeps windows below the top strip
    property int closeAfter: Spec.openHold
}
