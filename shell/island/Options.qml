pragma Singleton

import Quickshell
import qs.config

// What Settings changes. The defaults are in Config.
Singleton {
    // Island & bar
    readonly property string shape: Config.now.islandShape // auto, island, notch
    readonly property bool reserves: Config.now.topStrip === "reserve" // keeps windows below the top strip
    readonly property bool returnsOver: Config.now.topReturns === "over" // hidden, it comes back over the windows; false pushes them down
    readonly property int closeAfter: Config.now.closeAfter * 1000
    readonly property int breakEvery: Config.now.breakReminder * 3600000 // 0 is off
    readonly property list<string> games: Config.now.games // app ids that are games too
    readonly property bool followSaver: Config.now.followPowerSaver // power saver also stops the animations
}
